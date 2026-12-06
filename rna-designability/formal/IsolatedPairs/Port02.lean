import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace Port02
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 15))
def target : SecondaryStructure 15 := RivalList.make [edge! 0 10, edge! 1 8, edge! 2 4, edge! 5 7, edge! 11 14] (by decide)
private theorem h1 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h10 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 9 = .A)) → (¬ (w 9 = .U)) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := fun a b c d => by cases eq : w 9 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h14 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := fun a b c d => by cases eq : w 13 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h16 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (¬ (w 10 = .U)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h17 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (w 10 = .A)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h18 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 10 = .G)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h19 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 10 = .C)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h20 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 8 = .U)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h21 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 8 = .A)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h22 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 8 = .G)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h23 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 8 = .C)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h24 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 4 = .U)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h25 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 4 = .A)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 4 = .G)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 4 = .C)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 7 = .U)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 7 = .A)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 7 = .G)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 7 = .C)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 14 = .U)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 14 = .A)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 14 = .G)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 14 = .C)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h37 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h38 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h39 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h40 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 9 = .U) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h41 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 9 = .A) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h42 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 9 = .G) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h43 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 9 = .C) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h44 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 12 = .U) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h45 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 12 = .A) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h46 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 12 = .G) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h47 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 12 = .C) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h48 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 13 = .U) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h49 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 13 = .A) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h50 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 13 = .G) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h51 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 13 = .C) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h56 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h57 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h58 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h59 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h60 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h61 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h62 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h63 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 5 = .U) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 5 = .A) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 5 = .G) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h67 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h68 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 6 = .U) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h69 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 6 = .A) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h70 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 6 = .G) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h71 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 6 = .C) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h72 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h73 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h74 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 12 = .U) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 12 = .A) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 12 = .G) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h79 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 12 = .C) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h80 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h81 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h82 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 6 = .A) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 6 = .G) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 6 = .C) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 7 = .U) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 7 = .A) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 7 = .G) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 7 = .C) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 9 = .U) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 9 = .A) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 9 = .G) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 9 = .C) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 10 = .U) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 10 = .A) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 10 = .G) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 10 = .C) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 14 = .U) → (¬ (Compatible (w 2) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 14 = .A) → (¬ (Compatible (w 2) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 14 = .G) → (¬ (Compatible (w 2) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 14 = .C) → (¬ (Compatible (w 2) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 5 = .U) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 5 = .A) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 5 = .G) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 5 = .C) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 6 = .A) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h115 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 6 = .C) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 7 = .A) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h118 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 7 = .G) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 7 = .C) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 9 = .U) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 9 = .A) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 9 = .G) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 9 = .C) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 10 = .U) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 10 = .A) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 10 = .G) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h131 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 10 = .C) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h132 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 13 = .U) → (¬ (Compatible (w 3) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h133 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 13 = .A) → (¬ (Compatible (w 3) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h134 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 13 = .G) → (¬ (Compatible (w 3) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 13 = .C) → (¬ (Compatible (w 3) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 14 = .U) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 14 = .A) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 14 = .G) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 14 = .C) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h143 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h144 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 6 = .U) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 6 = .G) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 6 = .C) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 9 = .U) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 9 = .A) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 9 = .G) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 9 = .C) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 13 = .U) → (¬ (Compatible (w 4) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 13 = .A) → (¬ (Compatible (w 4) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 13 = .G) → (¬ (Compatible (w 4) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 13 = .C) → (¬ (Compatible (w 4) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h160 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h161 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h162 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .U) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .A) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 9 = .G) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .C) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h168 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 10 = .U) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h169 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 10 = .A) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h170 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 10 = .G) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h171 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 10 = .C) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 14 = .U) → (¬ (Compatible (w 5) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 14 = .A) → (¬ (Compatible (w 5) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 14 = .G) → (¬ (Compatible (w 5) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 14 = .C) → (¬ (Compatible (w 5) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 8 = .U) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 8 = .A) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 8 = .G) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 8 = .C) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 9 = .U) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 9 = .A) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 9 = .G) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 9 = .C) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 10 = .U) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 10 = .A) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 10 = .G) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 10 = .C) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 13 = .U) → (¬ (Compatible (w 6) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 13 = .A) → (¬ (Compatible (w 6) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 13 = .G) → (¬ (Compatible (w 6) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 13 = .C) → (¬ (Compatible (w 6) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 14 = .U) → (¬ (Compatible (w 6) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 14 = .A) → (¬ (Compatible (w 6) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 14 = .G) → (¬ (Compatible (w 6) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 14 = .C) → (¬ (Compatible (w 6) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 9 = .U) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 9 = .A) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 9 = .G) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 9 = .C) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 13 = .U) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 13 = .A) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 13 = .G) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 13 = .C) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 10 = .U) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (w 10 = .A) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (w 10 = .G) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (w 10 = .C) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 12 = .U) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (w 12 = .A) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (w 12 = .G) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (w 12 = .C) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 11 = .U) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 11 = .A) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 11 = .G) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h231 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 11 = .C) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h233 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 12 = .A) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 12 = .C) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 13 = .G) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h239 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 13 = .C) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h240 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 14 = .U) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h241 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 14 = .A) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h242 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 14 = .G) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h243 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 14 = .C) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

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

private theorem h284 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 1)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 1, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h285 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h286 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 12, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h288 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 13, edge! 1 12, edge! 2 10, edge! 3 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h289 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 13, edge! 1 12, edge! 3 10, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h290 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 13, edge! 1 12, edge! 5 10, edge! 6 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h291 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 13, edge! 1 12, edge! 6 10, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h292 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 13, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h293 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 9) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 13, edge! 9 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h295 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h302 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → (Compatible (w 3) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 3 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h303 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → (Compatible (w 3) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 3 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h304 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → (Compatible (w 4) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 4 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h307 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h310 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 5)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h311 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 5)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h312 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h313 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h314 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h315 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 3)) → False := by
  intro z0
  apply RivalList.ban d [edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h316 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 6)) → (Compatible (w 3) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 6, edge! 3 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h317 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 6)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 6, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h320 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 7)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 7, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h322 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 9)) → (Compatible (w 3) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 9, edge! 3 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h324 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 14)) → (Compatible (w 3) (w 13)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 2 14, edge! 3 13, edge! 8 12, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h325 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h326 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 6)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 6, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h328 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 7)) → (Compatible (w 4) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 7, edge! 4 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h330 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 14)) → (Compatible (w 4) (w 13)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 14, edge! 4 13, edge! 8 12, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h331 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 6)) → False := by
  intro z0
  apply RivalList.ban d [edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h332 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 9)) → (Compatible (w 6) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 9, edge! 6 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h333 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 9)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 9, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h334 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 14)) → (Compatible (w 6) (w 13)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 5 14, edge! 6 13, edge! 8 12, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h335 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 6) (w 7)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h336 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 6) (w 9)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 9, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h337 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 6) (w 14)) → (Compatible (w 7) (w 13)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 6 14, edge! 7 13, edge! 8 12, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h338 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 8) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h339 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 10)) → False := by
  intro z0
  apply RivalList.ban d [edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h342 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h344 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 14)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 14, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h345 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 14)) → (Compatible (w 10) (w 13)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 14, edge! 10 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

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

private theorem h352 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h81 d bad z x0 u72
  have u18 : (¬ (w 4 = .U)) := fun z => h104 d bad x0 z u78
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x1)
  exact h24 d bad u9 u18

private theorem h356 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 1 = .G)) → (¬ (w 2 = .G)) → (¬ (w 1 = .C)) → (¬ (w 2 = .C)) → (¬ (Compatible (w 2) (w 7))) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h64 d bad z x0 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h89 d bad z u29 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x3 x1)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x4 x2)
  exact h57 d bad u6 u9 x6

private theorem h360 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 9 = .G)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 2) (w 7))) → (¬ (Compatible (w 2) (w 9))) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 5) (w 9))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h165 d bad x0 z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h89 d bad z u29 x4
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x3)
  have u38 : (¬ (w 9 = .U)) := fun z => h92 d bad u9 z x5
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z x1)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u39 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z u39 u105
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h356 d bad x0 u8 x3 z x2 x4 x6 x8)
  exact h22 d bad u7 u36

private theorem h374 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 2 = .G) → False := by
  intro x0 x1
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h142 d bad u19 x0 z)
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h91 d bad x1 u31 z)
  exact h320 d bad u74 u87

private theorem h375 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 6 = .G)) → (¬ (w 1 = .C)) → (¬ (w 1 = .A)) → (Compatible (w 7) (w 9)) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z x4
  have u68 : (¬ (Compatible (w 1) (w 5))) := fun z => h311 d bad z x4
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h65 d bad z x0 u68
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad x0 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x3 u6 x2 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z x1)
  exact h71 d bad u8 u27 u69

private theorem h383 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → (¬ (Compatible (w 2) (w 9))) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 5) (w 9))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u37 : (¬ (w 9 = .A)) := fun z => h165 d bad x0 z x7
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h360 d bad x0 x2 x4 x3 z x5 x6 x7 x8)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z x1 x2)
  have u87 : (¬ (Compatible (w 4) (w 5))) := fun z => h320 d bad u74 z
  have u9 : (¬ (w 2 = .A)) := fun z => h92 d bad z u38 x5
  have u17 : (¬ (w 4 = .A)) := fun z => h140 d bad z x0 u87
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x4 x3)
  exact h25 d bad u10 u17

private theorem h385 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → (¬ (Compatible (w 4) (w 6))) → (¬ (Compatible (w 2) (w 9))) → (¬ (Compatible (w 6) (w 9))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h93 d bad z x0 x6
  have u26 : (¬ (w 6 = .U)) := fun z => h185 d bad z x0 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x4 x3)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x1 x2)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  exact h145 d bad u18 u25 x5

private theorem h388 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h72 d bad z x0 u70
  have u33 : (¬ (w 8 = .A)) := fun z => h212 d bad z x0 u105
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x2 x1)
  exact h21 d bad u6 u33

private theorem h391 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 2 = .C) → False := by
  intro x0 x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h143 d bad u20 x0 z)
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h90 d bad x1 u32 z)
  exact h320 d bad u74 u87

private theorem h394 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h161 d bad x0 z u92
  have u26 : (¬ (w 6 = .U)) := fun z => h177 d bad z u29 u96
  exact h7 d bad u25 u26 x2 x1

private theorem h396 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → (¬ (w 2 = .G)) → (¬ (w 5 = .G)) → (w 4 = .G) → (¬ (w 5 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u18 : (¬ (w 4 = .U)) := fun z => h145 d bad z x0 x1
  have u30 : (¬ (w 7 = .U)) := fun z => h176 d bad x0 z u96
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u21 : (¬ (w 5 = .A)) := fun z => h28 d bad z u30
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x5 z x3)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h143 d bad x4 u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad u23 z
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h317 d bad z u87
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  exact h85 d bad u10 x0 u73

private theorem h397 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 4) (w 6))) → (¬ (w 2 = .G)) → (¬ (w 6 = .G)) → (¬ (w 5 = .G)) → (w 4 = .G) → (¬ (w 5 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h147 d bad x4 z x0
  have u25 : (¬ (w 6 = .A)) := fun z => h396 d bad z x0 x1 x3 x4 x5
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x2)
  have u17 : (¬ (w 4 = .A)) := fun z => h144 d bad z u26 x0
  have u21 : (¬ (w 5 = .A)) := fun z => h160 d bad z u26 u92
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x5 z x3)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h143 d bad x4 u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad u23 z
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h317 d bad z u87
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  exact h84 d bad u9 u26 u73

private theorem h398 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 3 = .G)) → (¬ (w 2 = .G)) → (¬ (w 5 = .G)) → (w 4 = .G) → (¬ (w 5 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h106 d bad z x4 u78
  have u21 : (¬ (w 5 = .A)) := fun z => h160 d bad z x0 u92
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x5 z x3)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h143 d bad x4 u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad u23 z
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h317 d bad z u87
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 u11
  have u9 : (¬ (w 2 = .A)) := fun z => h84 d bad z x0 u73
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x1)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u17 : (¬ (w 4 = .A)) := fun z => h105 d bad u14 z u78
  exact h25 d bad u10 u17

private theorem h399 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 3 = .G)) → (¬ (w 2 = .G)) → (¬ (w 5 = .G)) → (w 4 = .G) → (¬ (w 5 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h106 d bad z x4 u78
  have u30 : (¬ (w 7 = .U)) := fun z => h176 d bad x0 z u96
  have u21 : (¬ (w 5 = .A)) := fun z => h28 d bad z u30
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x5 z x3)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h143 d bad x4 u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad u23 z
  have u80 : (¬ (Compatible (w 3) (w 6))) := fun z => h326 d bad z u87
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 u11
  have u14 : (¬ (w 3 = .U)) := fun z => h113 d bad z x0 u80
  exact h4 d bad u13 u14 u15 x1

private theorem h404 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 9 = .G) → (w 8 = .U) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h352 d bad x0 x3 z)
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h120 d bad x0 x2 z)
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h94 d bad u11 x1 z)
  exact h322 d bad u75 u82

private theorem h408 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 9 = .G) → (¬ (w 2 = .G)) → (¬ (w 2 = .A)) → (w 8 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h105 d bad x0 z u78
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h121 d bad x0 x4 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x3 u10 z x2)
  exact h94 d bad u11 x1 u75

private theorem h416 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .G)) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h388 d bad z x0 x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 x2 x1)
  have u6 : (¬ (w 1 = .U)) := fun z => h73 d bad z u37 u70
  have u34 : (¬ (w 8 = .U)) := fun z => h213 d bad z u37 u105
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x3 x0)
  exact h20 d bad u5 u34

private theorem h418 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h80 d bad z x0 u72
  have u17 : (¬ (w 4 = .A)) := fun z => h105 d bad x0 z u78
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x2 x1)
  exact h25 d bad u10 u17

private theorem h436 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 3 = .A)) → (¬ (w 3 = .G)) → (¬ (w 9 = .G)) → (w 8 = .G) → (¬ (w 2 = .G)) → (w 5 = .U) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 5) (w 9))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad x4 z u105
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h383 d bad x6 u39 x3 x5 x0 z x7 x8 x9)
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x5 x0
  have u82 : (¬ (Compatible (w 3) (w 8))) := fun z => h322 d bad u75 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x1 u14 z x2)
  exact h122 d bad u15 x4 u82

private theorem h441 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (w 3 = .A) → (¬ (w 6 = .G)) → (¬ (w 5 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h352 d bad x1 x4 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z u11
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad u11 z)
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h397 d bad z x4 x2 x3 u20 x0)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x0 u23 x3)
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  exact h116 d bad x1 u30 u81

private theorem h445 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (¬ (w 6 = .C)) → (¬ (w 5 = .U)) → (¬ (w 6 = .G)) → (¬ (w 5 = .G)) → (¬ (Compatible (w 6) (w 9))) → (¬ (Compatible (w 4) (w 9))) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x7 u72
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z x0 x6
  have u26 : (¬ (w 6 = .U)) := fun z => h185 d bad z x0 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x1 x3)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x8)
  have u30 : (¬ (w 7 = .U)) := fun z => h176 d bad u25 z u96
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h85 d bad u10 u25 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h28 d bad z u30
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x2 z x4)
  exact h111 d bad x7 u23 u79

private theorem h446 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 5 = .U)) → (Compatible (w 7) (w 8)) → (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h312 d bad z x2
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x4 z u69
  have u68 : (¬ (Compatible (w 1) (w 5))) := fun z => h310 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h66 d bad x4 z u68
  have u98 : (¬ (Compatible (w 6) (w 9))) := fun z => h336 d bad z x2
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h333 d bad z x2
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x4 x3 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x3 u72
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x4 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h445 d bad z x0 x1 u28 u24 u98 u90 x3 x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u21 : (¬ (w 5 = .A)) := fun z => h164 d bad z u38 u93
  have u25 : (¬ (w 6 = .A)) := fun z => h184 d bad z u38 u98
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x1 z u24)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 u28)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x5)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h111 d bad x3 u23 z)
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h84 d bad u9 u26 z)
  exact h316 d bad u73 u79

private theorem h448 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x0 z)
  have u61 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h39 d bad x0 x1 z)
  have u106 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h219 d bad u36 u43 z)
  exact h284 d bad u61 u106

private theorem h449 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 13 = .U)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → (¬ (w 13 = .G)) → (w 2 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad x0 z u117
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h101 d bad x5 u57 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 x1 z x4)
  have u85 : (¬ (Compatible (w 3) (w 13))) := fun z => h324 d bad u77 z x2 x3
  exact h135 d bad x6 u55 u85

private theorem h450 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 12 = .G)) → (w 10 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad x0 z u116
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h240 d bad x3 u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z x1)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  exact h251 d bad x2 u51 u114

private theorem h452 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 0 = .C) → (w 2 = .U) → (w 9 = .A) → (w 3 = .G) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad x3 x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad x0 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad x1 z u63
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad x1 z u64
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u107 : (¬ (Compatible (w 8) (w 12))) := fun z => h449 d bad x0 u54 z u109 u56 x2 x4
  exact h223 d bad x5 u51 u107

private theorem h453 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (Compatible (w 7) (w 8)) → (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u68 : (¬ (Compatible (w 1) (w 5))) := fun z => h310 d bad z x1
  have u24 : (¬ (w 5 = .G)) := fun z => h66 d bad x3 z u68
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h333 d bad z x1
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x2 u72
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x3 z u70
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h446 d bad z x0 x1 x2 x3 x4)
  have u32 : (¬ (w 7 = .G)) := fun z => h178 d bad u27 z u96
  have u80 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h115 d bad x2 u27 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h30 d bad z u32
  have u87 : (¬ (Compatible (w 4) (w 5))) := fun z => h326 d bad u80 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x0 u23 u24)
  have u18 : (¬ (w 4 = .U)) := fun z => h141 d bad z u21 u87
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h164 d bad u21 z u93
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x4)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad u37 z u108
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h205 d bad u30 u37 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h190 d bad u27 u44 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h452 d bad z u3 u10 u37 x2 u36
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h450 d bad u45 z u44 u37)
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x3 u52 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h291 d bad z u71 u99 u103
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  exact h50 d bad u3 u56 u64

private theorem h454 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (w 0 = .C) → (w 2 = .A) → (w 9 = .U) → (w 3 = .G) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad x3 x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad x0 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad x0 z u117
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h100 d bad x2 u58 z)
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad x1 z u63
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad x1 z u64
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad x5 u51 z)
  have u85 : (Compatible (w 3) (w 13)) := Classical.byContradiction (fun z => h135 d bad x4 u55 z)
  exact h324 d bad u77 u85 u107 u109

private theorem h455 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 7) (w 8)) → (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x2 x1 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x1 u72
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x2 z u70
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h312 d bad z x0
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h333 d bad z x0
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x2 z u69
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h453 d bad z x0 x1 x2 x3)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h165 d bad u22 z u93
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 u28 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 u38 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x3)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h190 d bad u27 u44 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h454 d bad z u3 u9 u38 x1 u36
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h241 d bad u38 u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad u112 z
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u55 : (¬ (w 13 = .C)) := fun z => h255 d bad u44 z u115
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x2 u52 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 u56 z)
  exact h291 d bad u64 u71 u99 u103

private theorem h456 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 9 = .U) → (w 10 = .G) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 x3 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad x1 x2 z u103
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x5 z u69
  have u27 : (¬ (w 6 = .C)) := fun z => h190 d bad z x4 u99
  exact h394 d bad x0 u28 u27

private theorem h457 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 5 = .U)) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 9 = .U) → (w 10 = .G) → (¬ (w 5 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h176 d bad x0 z u96
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h184 d bad x0 x4 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h28 d bad z u30
  have u94 : (¬ (Compatible (w 5) (w 10))) := fun z => h290 d bad x2 x3 z u98
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x1 z x6)
  exact h170 d bad u23 x5 u94

private theorem h458 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 5 = .U)) → (w 2 = .A) → (¬ (w 5 = .G)) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h160 d bad z x0 u92
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h84 d bad x2 x0 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x1 z x3)
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  exact h111 d bad x4 u23 u79

private theorem h459 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 2 = .A) → False := by
  intro x0 x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h141 d bad u18 x0 z)
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h88 d bad x1 u30 z)
  exact h320 d bad u74 u87

private theorem h460 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 11 = .U) → (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u1 : (¬ (w 0 = .A)) := fun z => h277 d bad z x1
  have u2 : (¬ (w 0 = .U)) := fun z => h279 d bad z x1
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad x1 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad x1 z u117
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad x1 z u116
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u102 : (¬ (Compatible (w 7) (w 8))) := fun z => h455 d bad z x2 x3 x4
  have u31 : (¬ (w 7 = .C)) := fun z => h202 d bad z u36 u102
  have u24 : (¬ (w 5 = .G)) := fun z => h31 d bad z u31
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x3 x2 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x2 u72
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z x0 u90
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h241 d bad x0 u57 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad u112 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u55 : (¬ (w 13 = .C)) := fun z => h255 d bad u44 z u115
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x3 u52 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 u56 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h456 d bad z u64 u71 x0 u44 x3
  have u25 : (¬ (w 6 = .A)) := fun z => h457 d bad z u22 u64 u71 x0 u44 u24
  have u26 : (¬ (w 6 = .U)) := fun z => h458 d bad z u22 u9 u24 x2
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z u9
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad u23 z u92
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  exact h7 d bad u25 u26 u27 u28

private theorem h461 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x2 x1 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x1 u72
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x2 z u70
  have u1 : (¬ (w 0 = .A)) := fun z => h277 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h279 d bad z x0
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u38 : (¬ (w 9 = .U)) := fun z => h460 d bad z x0 x1 x2 x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z u37 u90
  have u10 : (¬ (w 2 = .U)) := fun z => h452 d bad x0 u3 z u37 x1 u36
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  exact h3 d bad u9 u10 u11 x3

private theorem h462 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 11 = .U)) → (w 3 = .G) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x3 x2 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x3 z u70
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h153 d bad u18 z u90
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h454 d bad z u3 x0 u38 x2 u36
  exact h12 d bad u45 x1 u47 u48

private theorem h463 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 5 = .U)) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 10 = .G) → (w 9 = .A) → (¬ (w 5 = .G)) → (¬ (Compatible (w 4) (w 9))) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad x0 z u92
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h170 d bad x0 x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u98 : (¬ (Compatible (w 6) (w 9))) := fun z => h290 d bad x2 x3 u94 z
  exact h445 d bad x5 u27 x1 u28 x6 u98 x7 x8 x9

private theorem h464 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 9 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x4
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x3 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x3 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad x0 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h205 d bad u30 x3 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad x1 x2 z u103
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x4 z u69
  have u27 : (¬ (w 6 = .C)) := fun z => h190 d bad z u44 u99
  exact h7 d bad u25 u26 u27 u28

private theorem h465 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 10 = .G) → (w 9 = .A) → (¬ (w 5 = .G)) → (¬ (Compatible (w 4) (w 9))) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u23 : (¬ (w 5 = .C)) := fun z => h463 d bad z x0 x2 x3 x4 x5 x6 x7 x8 x9
  exact h6 d bad x1 x0 u23 x6

private theorem h466 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x1 z u70
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad x1 x0 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x0 u72
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u102 : (¬ (Compatible (w 7) (w 8))) := fun z => h455 d bad z x0 x1 x2
  have u31 : (¬ (w 7 = .C)) := fun z => h202 d bad z u36 u102
  have u24 : (¬ (w 5 = .G)) := fun z => h31 d bad z u31
  have u46 : (¬ (w 11 = .U)) := fun z => h461 d bad z x0 x1 x2
  have u9 : (¬ (w 2 = .A)) := fun z => h462 d bad z u46 x0 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad u10 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h152 d bad u17 z u90
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad u37 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h450 d bad u45 z u44 u37)
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x1 u52 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 u56 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h464 d bad z u64 u71 u37 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h465 d bad z u21 u64 u71 u44 u37 u24 u90 x0 x2)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h140 d bad u17 u22 z)
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h89 d bad u10 u29 z)
  exact h320 d bad u74 u87

private theorem h467 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 5 = .U) → False := by
  intro x0 x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u74 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h89 d bad x0 u29 z)
  have u87 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h140 d bad u17 x1 z)
  exact h320 d bad u74 u87

private theorem h468 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (Compatible (w 1) (w 12)) → (Compatible (w 0) (w 13)) → (w 6 = .G) → (w 5 = .U) → (w 10 = .G) → (w 9 = .A) → (¬ (w 3 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h86 d bad x0 x3 z)
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h98 d bad x0 x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h106 d bad z u20 u78
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u83 : (¬ (Compatible (w 3) (w 9))) := fun z => h288 d bad x2 x1 u76 z
  have u13 : (¬ (w 3 = .A)) := fun z => h108 d bad z x4 u79
  have u14 : (¬ (w 3 = .U)) := fun z => h125 d bad z x6 u83
  exact h4 d bad u13 u14 u15 x7

private theorem h469 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (w 5 = .U) → (w 9 = .A) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h467 d bad z x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h165 d bad x1 x2 z)
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad z u36 u97
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h394 d bad x1 z u27)
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x2 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x2 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x3 x4
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h228 d bad x2 z u109
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h450 d bad u45 z u44 x2)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x3 u52 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h468 d bad z u71 x0 u28 x1 u44 x2 u16
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x4 u11
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x4 u11
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h130 d bad u15 u44 z)
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h153 d bad u18 x2 z)
  exact h289 d bad x0 u71 u84 u90

private theorem h470 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → (¬ (w 13 = .G)) → (w 0 = .C) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad x2 z
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h46 d bad x2 x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad x0 z u118
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u46 : (¬ (w 11 = .U)) := fun z => h228 d bad x3 z u109
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  exact h14 d bad u53 u54 u55 x1

private theorem h471 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .A) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x2
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x1 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x1 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h165 d bad x0 x1 z)
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad z u36 u97
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h394 d bad x0 z u27)
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h469 d bad z x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad u3 z u64
  have u52 : (¬ (w 12 = .G)) := fun z => h470 d bad z u56 u3 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h450 d bad z u52 u44 x1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad x1 u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h173 d bad x0 u57 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad u36 u51 z)
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h195 d bad u28 u55 z)
  exact h334 d bad u95 u100 u107 u109

private theorem h472 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 5 = .U)) → (w 9 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h70 d bad x3 x0 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h162 d bad z x0 u92
  have u31 : (¬ (w 7 = .C)) := fun z => h179 d bad x0 z u96
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h313 d bad u69 z
  have u24 : (¬ (w 5 = .G)) := fun z => h31 d bad z u31
  have u30 : (¬ (w 7 = .U)) := fun z => h205 d bad z x2 u103
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 u23 u24)
  exact h28 d bad u21 u30

private theorem h473 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .A)) → (Compatible (w 8) (w 12)) → (w 13 = .C) → (Compatible (w 9) (w 11)) → (w 14 = .A) → (¬ (w 3 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h106 d bad z x0 u78
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h159 d bad x0 x3 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x1 z u15 x6)
  have u86 : (¬ (Compatible (w 3) (w 14))) := fun z => h330 d bad z u91 x2 x4
  exact h137 d bad u14 x5 u86

private theorem h474 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (¬ (w 13 = .G)) → (w 9 = .A) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x2 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x2 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u52 : (¬ (w 12 = .G)) := fun z => h470 d bad z x1 u3 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h450 d bad z u52 u44 x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad u36 u51 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x1)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad x2 u46 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h471 d bad z x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h472 d bad z u22 x2 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x3 x4
  have u13 : (¬ (w 3 = .A)) := fun z => h441 d bad u22 z u28 x0 x4
  have u20 : (¬ (w 4 = .G)) := fun z => h473 d bad z u13 u107 u55 u109 u57 u16
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x4 u11
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h122 d bad u15 u36 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u10 : (¬ (w 2 = .U)) := fun z => h93 d bad z x2 u75
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z u9
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z x0)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad u15 u32 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h211 d bad u32 u55 z)
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u101 : (¬ (Compatible (w 6) (w 14))) := fun z => h337 d bad z u104 u107 u109
  have u25 : (¬ (w 6 = .A)) := fun z => h145 d bad u18 z u88
  have u26 : (¬ (w 6 = .U)) := fun z => h197 d bad z u57 u101
  exact h7 d bad u25 u26 u27 u28

private theorem h475 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u68 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h66 d bad x1 x0 z)
  have u102 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h202 d bad u31 u36 z)
  exact h310 d bad u68 u102

private theorem h476 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h475 d bad z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x1 x2
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x0 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x0 z u108
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u22 : (¬ (w 5 = .U)) := fun z => h471 d bad z x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h472 d bad z u22 x0 x1
  have u13 : (¬ (w 3 = .A)) := fun z => h441 d bad u22 z u28 u24 x2
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h474 d bad u24 z x0 x1 x2)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 u56 z)
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad u64 z
  have u46 : (¬ (w 11 = .U)) := fun z => h228 d bad x0 z u109
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h450 d bad u45 z u44 x0)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x1 u52 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h464 d bad z u64 u71 x0 x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad u23 z
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h170 d bad u23 u44 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x2 u11
  have u98 : (¬ (Compatible (w 6) (w 9))) := fun z => h290 d bad u64 u71 u94 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h122 d bad u15 u36 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad u15 u32 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  exact h385 d bad x0 u27 u28 x2 u11 u88 u75 u98

private theorem h477 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 3 = .A)) → (w 13 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x2 u118
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x3 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x3 x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x3
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 x2 z)
  have u110 : (¬ (Compatible (w 9) (w 12))) := fun z => h293 d bad u64 z
  have u49 : (¬ (w 12 = .A)) := fun z => h233 d bad u38 z u110
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad u64 z
  have u45 : (¬ (w 11 = .A)) := fun z => h229 d bad u38 z u109
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x3 u52 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x3 x4
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x4 x0
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x1 u14 z u16)
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h122 d bad u15 u36 z)
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h130 d bad u15 u44 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h289 d bad u64 u71 u84 z
  have u9 : (¬ (w 2 = .A)) := fun z => h92 d bad z u38 u75
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x0 x4)
  exact h25 d bad u10 u17

private theorem h478 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 13 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h475 d bad z x2
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x2 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x1 u118
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 x1 z)
  have u110 : (¬ (Compatible (w 9) (w 12))) := fun z => h293 d bad u64 z
  have u49 : (¬ (w 12 = .A)) := fun z => h233 d bad u38 z u110
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad u64 z
  have u45 : (¬ (w 11 = .A)) := fun z => h229 d bad u38 z u109
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x2 u52 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h456 d bad z u64 u71 u38 u44 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h457 d bad z u22 u64 u71 u38 u44 u24
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x2 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h441 d bad u22 z x0 u24 x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h477 d bad z u13 x1 x2 x3)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad u11 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z u11
  have u26 : (¬ (w 6 = .U)) := fun z => h398 d bad z u16 x3 u24 u20 u22
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z x0)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h164 d bad u21 u38 z)
  have u97 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h182 d bad u27 u36 z)
  exact h332 d bad u93 u97

private theorem h479 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 5 = .A) → (w 6 = .G) → (Compatible (w 1) (w 12)) → (Compatible (w 0) (w 13)) → (w 10 = .G) → (w 9 = .U) → (¬ (w 3 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h86 d bad x0 x2 z)
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h98 d bad x0 x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h106 d bad z u20 u78
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u83 : (¬ (Compatible (w 3) (w 9))) := fun z => h288 d bad x4 x3 u76 z
  have u14 : (¬ (w 3 = .U)) := fun z => h109 d bad z x1 u79
  have u13 : (¬ (w 3 = .A)) := fun z => h124 d bad z x6 u83
  exact h4 d bad u13 u14 u15 x7

private theorem h480 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x1 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x1 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h475 d bad z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x1 x2
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h50 d bad u3 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x0 u118
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad u64 z
  have u110 : (¬ (Compatible (w 9) (w 12))) := fun z => h293 d bad u64 z
  have u45 : (¬ (w 11 = .A)) := fun z => h229 d bad u38 z u109
  have u49 : (¬ (w 12 = .A)) := fun z => h233 d bad u38 z u110
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h78 d bad x1 u52 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h456 d bad z u64 u71 u38 u44 x1
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h478 d bad z x0 x1 x2)
  have u23 : (¬ (w 5 = .C)) := fun z => h162 d bad z u28 u92
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h479 d bad z u21 u28 u71 u64 u44 u38 u16
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 u11
  exact h477 d bad u11 u13 x0 x1 x2

private theorem h482 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 12 = .G)) → (w 10 = .G) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad x0 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h241 d bad x3 u57 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z x1)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  exact h251 d bad x2 u51 u114

private theorem h483 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .G)) → (w 5 = .A) → (w 6 = .G) → (¬ (w 13 = .G)) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → (w 10 = .G) → (w 9 = .U) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h482 d bad z x0 x6 x7
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 x5 x4)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad x7 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h172 d bad x1 u58 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z x0)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x3)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad x8 u51 z)
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h195 d bad x2 u55 z)
  exact h334 d bad u95 u100 u107 u109

private theorem h484 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → (¬ (w 13 = .G)) → (w 0 = .C) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad x2 z
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h46 d bad x2 x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad x0 z u118
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u45 : (¬ (w 11 = .A)) := fun z => h229 d bad x3 z u109
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  exact h14 d bad u53 u54 u55 x1

private theorem h485 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 5 = .U)) → (¬ (w 12 = .G)) → (¬ (w 13 = .G)) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → (w 10 = .G) → (w 9 = .U) → (¬ (w 5 = .G)) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h162 d bad z x0 u92
  have u21 : (¬ (w 5 = .A)) := fun z => h483 d bad x2 z x0 x3 x4 x5 x6 x7 x9
  exact h6 d bad u21 x1 u23 x8

private theorem h486 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 5 = .U)) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h475 d bad z x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x2 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x2
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u56 : (¬ (w 13 = .G)) := fun z => h480 d bad z x2 x3
  have u52 : (¬ (w 12 = .G)) := fun z => h484 d bad z u56 u3 u38
  have u28 : (¬ (w 6 = .G)) := fun z => h485 d bad z x1 u52 u56 u48 u47 u44 u38 u24 u36
  have u13 : (¬ (w 3 = .A)) := fun z => h441 d bad x1 z u28 u24 x3
  have u46 : (¬ (w 11 = .U)) := fun z => h482 d bad z u52 u44 u38
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad u36 u51 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x2 x3
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h391 d bad x0 z
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h211 d bad u32 u55 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x3 u11
  have u101 : (¬ (Compatible (w 6) (w 14))) := fun z => h337 d bad z u104 u107 u109
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u25 : (¬ (w 6 = .A)) := fun z => h196 d bad z u58 u101
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h122 d bad u15 u36 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad u15 u32 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u17 : (¬ (w 4 = .A)) := fun z => h144 d bad z u26 u88
  have u9 : (¬ (w 2 = .A)) := fun z => h92 d bad z u38 u75
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  exact h3 d bad u9 u10 u11 x3

private theorem h487 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x1 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x1 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u56 : (¬ (w 13 = .G)) := fun z => h480 d bad z x1 x2
  have u52 : (¬ (w 12 = .G)) := fun z => h484 d bad z u56 u3 u38
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h475 d bad z x1
  have u28 : (¬ (w 6 = .G)) := fun z => h485 d bad z x0 u52 u56 u48 u47 u44 u38 u24 u36
  have u23 : (¬ (w 5 = .C)) := fun z => h486 d bad z x0 x1 x2
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x0 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad u21 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h164 d bad u21 u38 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  exact h182 d bad u27 u36 u97

private theorem h488 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h487 d bad z x1 x2)
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x1 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x1 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 u38 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x1 z u69
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 u28 z)
  have u97 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h182 d bad u27 u36 z)
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h332 d bad z u97
  have u68 : (¬ (Compatible (w 1) (w 5))) := fun z => h311 d bad z u103
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x1 x2
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad x0 z u78
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h122 d bad x0 u36 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u66 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z u82
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 u11
  exact h436 d bad u11 u13 u16 u40 u36 x2 u22 u66 u93 u68

private theorem h489 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u15 : (¬ (w 3 = .C)) := fun z => h488 d bad z x1 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x1 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 x0
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x2 x0
  exact h4 d bad u13 u14 u15 u16

private theorem h490 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h74 d bad x0 z u70
  have u39 : (¬ (w 9 = .C)) := fun z => h215 d bad u36 z u105
  have u4 : (¬ (w 0 = .G)) := fun z => h448 d bad z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h466 d bad z x0 x1
  have u37 : (¬ (w 9 = .A)) := fun z => h476 d bad z x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u56 : (¬ (w 13 = .G)) := fun z => h480 d bad z x0 x1
  have u52 : (¬ (w 12 = .G)) := fun z => h484 d bad z u56 u3 u38
  have u46 : (¬ (w 11 = .U)) := fun z => h482 d bad z u52 u44 u38
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h223 d bad u36 u51 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h487 d bad z x0 x1)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 u38 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u28 : (¬ (w 6 = .G)) := fun z => h70 d bad x0 z u69
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 u28 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h488 d bad z x0 x1
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h489 d bad z x0 x1)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad u11 z)
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h159 d bad u20 u55 z)
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h147 d bad u20 u27 z)
  have u86 : (¬ (Compatible (w 3) (w 14))) := fun z => h330 d bad z u91 u107 u109
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u13 : (¬ (w 3 = .A)) := fun z => h136 d bad z u58 u86
  have u14 : (¬ (w 3 = .U)) := fun z => h117 d bad z u29 u81
  exact h4 d bad u13 u14 u15 u16

private theorem h491 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h59 d bad x0 x1 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h151 d bad u20 u35 z)
  exact h304 d bad u66 u89

private theorem h492 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 1 = .A) → False := by
  intro x0 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x1 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u68 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h64 d bad x1 x0 z)
  have u102 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h200 d bad u29 u34 z)
  exact h310 d bad u68 u102

private theorem h493 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 5 = .U)) → (w 3 = .U) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x3
  have u31 : (¬ (w 7 = .C)) := fun z => h179 d bad x0 z u96
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h86 d bad x3 x0 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h31 d bad z u31
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 u23 u24)
  exact h109 d bad x2 u21 u79

private theorem h496 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h256 d bad z x0 u116
  have u57 : (¬ (w 14 = .A)) := fun z => h269 d bad x0 z u119
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x1 x2)
  exact h33 d bad u46 u57

private theorem h497 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad x0 z u117
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  exact h14 d bad u53 u54 x1 x2

private theorem h498 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2 x3
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h497 d bad z x0 x1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x2 x3)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  exact h14 d bad u53 u54 x0 x1

private theorem h499 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h257 d bad z x0 u116
  have u58 : (¬ (w 14 = .U)) := fun z => h268 d bad x0 z u119
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 x1 x2)
  exact h32 d bad u45 u58

private theorem h501 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (Compatible (w 2) (w 14)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → (Compatible (w 9) (w 11)) → (w 8 = .U) → (w 3 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad x5 x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad x0 z u118
  have u85 : (¬ (Compatible (w 3) (w 13))) := fun z => h324 d bad x1 z u107 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x2 x3)
  exact h133 d bad x6 u53 u85

private theorem h502 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → False := by
  intro x0 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x1 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad x0 z)
  have u61 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h37 d bad x0 x1 z)
  have u106 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h217 d bad u34 u41 z)
  exact h284 d bad u61 u106

private theorem h503 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 12 = .G)) → (w 0 = .A) → (w 8 = .U) → (w 9 = .G) → (w 3 = .U) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x4 x0 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad x0 z u117
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h102 d bad x6 u60 z)
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u49 : (¬ (w 12 = .A)) := fun z => h501 d bad z u77 u55 u56 u109 x3 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h44 d bad x2 z u63
  exact h13 d bad u49 u50 u51 x1

private theorem h505 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → (w 0 = .A) → False := by
  intro x0 x1
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad x1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h258 d bad z x0 u116
  have u59 : (¬ (w 14 = .C)) := fun z => h271 d bad x0 z u119
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  exact h35 d bad u48 u59

private theorem h507 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 10 = .U) → (¬ (w 5 = .U)) → (w 9 = .G) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h163 d bad z x0 u92
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h186 d bad x0 x5 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x4 x6 u24)
  have u94 : (¬ (Compatible (w 5) (w 10))) := fun z => h290 d bad x1 x2 z u98
  exact h168 d bad u21 x3 u94

private theorem h510 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 10 = .U) → (w 9 = .G) → (¬ (w 5 = .U)) → (w 4 = .G) → (¬ (w 3 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h399 d bad x0 x7 x8 z x6 x5)
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h188 d bad x0 x3 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h291 d bad x1 x2 u99 z
  exact h206 d bad u31 x4 u103

private theorem h511 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .U) → (w 2 = .C) → (¬ (w 3 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h491 d bad z x2
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x4
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h60 d bad x0 x1 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z x0
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u28 : (¬ (w 6 = .G)) := fun z => h493 d bad z u22 x1 x2
  have u39 : (¬ (w 9 = .C)) := fun z => h155 d bad u20 z u90
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h416 d bad u8 z u39 u7)
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z u40 u62
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad u40 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u47 : (¬ (w 11 = .C)) := fun z => h503 d bad z u52 u1 u34 u40 x1 x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h243 d bad u40 u59 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad u112 z
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad x0 u50 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 u54 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h507 d bad z u64 u71 u42 u22 u40 u23
  have u25 : (¬ (w 6 = .A)) := fun z => h510 d bad z u64 u71 u42 u40 u22 u20 x3 x4
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h68 d bad x0 u26 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h398 d bad u26 x3 x4 z u20 u22)
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h313 d bad u69 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  exact h206 d bad u31 u40 u103

private theorem h512 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 6 = .G)) → (¬ (w 6 = .A)) → (w 9 = .C) → (w 8 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x0 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h167 d bad x0 x3 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x2 z u27 x1)
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  exact h181 d bad u26 x4 u97

private theorem h513 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad x1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u68 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h65 d bad x1 x0 z)
  have u102 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h201 d bad u30 u33 z)
  exact h310 d bad u68 u102

private theorem h514 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (w 9 = .C) → (w 8 = .A) → (w 3 = .U) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x6
  have u28 : (¬ (w 6 = .G)) := fun z => h493 d bad z x0 x5 x6
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x2 x0 u23 z)
  exact h512 d bad u24 u28 x1 x3 x4

private theorem h515 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad x1 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z)
  have u61 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h36 d bad x0 x1 z)
  have u106 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h216 d bad u33 u42 z)
  exact h284 d bad u61 u106

private theorem h516 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (w 6 = .G) → (w 7 = .A) → (¬ (w 11 = .U)) → (¬ (w 11 = .A)) → (w 10 = .A) → (w 9 = .C) → (w 8 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad x7 x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad x5 x0 z)
  have u111 : (¬ (Compatible (w 9) (w 13))) := fun z => h342 d bad z u114
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u56 : (¬ (w 13 = .G)) := fun z => h238 d bad x6 z u111
  have u60 : (¬ (w 14 = .G)) := fun z => h242 d bad x6 z u112
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x4 x3 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad x6 u48 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u101 : (Compatible (w 6) (w 14)) := Classical.byContradiction (fun z => h199 d bad x1 u59 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u104 : (¬ (Compatible (w 7) (w 13))) := fun z => h337 d bad u101 z u107 u109
  exact h208 d bad x2 u54 u104

private theorem h517 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (¬ (w 11 = .A)) → (w 10 = .A) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h252 d bad x4 x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h264 d bad z x0 u118
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h345 d bad z u115
  have u60 : (¬ (w 14 = .G)) := fun z => h242 d bad x5 z u112
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x3 x2 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  exact h13 d bad u49 x1 u51 u52

private theorem h518 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 12 = .U)) → (w 0 = .U) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad x3 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x1 u51 u52)
  exact h45 d bad x2 u49 u63

private theorem h519 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (w 9 = .C) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x3 u62
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x3 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x4
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h517 d bad z x0 u46 u45 u41 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h518 d bad z x0 u2 x3
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x0 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad x4 u49 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h49 d bad u2 u53 z)
  exact h289 d bad u64 u71 x1 x2

private theorem h520 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 12 = .U) → (¬ (w 11 = .U)) → (¬ (w 11 = .A)) → (w 10 = .A) → (w 9 = .C) → (w 8 = .A) → (w 3 = .U) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h493 d bad x0 z x7 x8)
  have u29 : (¬ (w 7 = .A)) := fun z => h516 d bad x1 x0 z x2 x3 x4 x5 x6
  exact h29 d bad u22 u29

private theorem h521 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (w 13 = .U) → (Compatible (w 9) (w 11)) → (w 14 = .C) → (Compatible (w 8) (w 12)) → (¬ (w 5 = .A)) → (w 9 = .C) → (w 8 = .A) → (w 3 = .U) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x9
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x5 x0 u23 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h514 d bad x0 z x5 x6 x7 x8 x9)
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h175 d bad u24 x3 z)
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h192 d bad u25 x1 z)
  exact h334 d bad u95 u100 x4 x2

private theorem h522 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 2 = .C) → (¬ (w 3 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h491 d bad z x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h80 d bad z x0 u72
  have u5 : (¬ (w 1 = .A)) := fun z => h511 d bad z x0 x1 x2 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h408 d bad x0 z x3 u9 u33
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h416 d bad u8 u40 z u7)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z u39 u62
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h155 d bad u20 u39 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad u39 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z u6
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h129 d bad x0 u41 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h519 d bad z u84 u90 u39 u6)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad u41 u50 z)
  have u111 : (¬ (Compatible (w 9) (w 13))) := fun z => h342 d bad z u114
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u56 : (¬ (w 13 = .G)) := fun z => h238 d bad u39 z u111
  have u60 : (¬ (w 14 = .G)) := fun z => h242 d bad u39 z u112
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad u39 u48 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u28 : (¬ (w 6 = .G)) := fun z => h520 d bad z u50 u46 u45 u41 u39 u33 x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h521 d bad z u54 u109 u59 u107 u21 u39 u33 x0 x1)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 u28 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h117 d bad x0 u29 z)
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h147 d bad u20 u27 z)
  exact h328 d bad u81 u88

private theorem h523 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (Compatible (w 3) (w 10)) → (w 1 = .A) → (Compatible (w 4) (w 9)) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x4 u62
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x4 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z x2
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h44 d bad u1 x0 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad x2 x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h289 d bad z u71 x1 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h230 d bad x4 z u109
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad u1 z u64
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  exact h14 d bad u53 u54 u55 u56

private theorem h524 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 12 = .U)) → (¬ (w 12 = .G)) → (w 10 = .U) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h242 d bad x4 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z x0 u119
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x1 u51 x2)
  exact h249 d bad x3 u49 u114

private theorem h526 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (¬ (w 5 = .U)) → (w 9 = .C) → (w 8 = .A) → (w 3 = .A) → (¬ (w 5 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 x5 x0)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h441 d bad x1 x4 z x0 x6)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h187 d bad u28 x2 z)
  have u102 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h201 d bad u30 x3 z)
  exact h336 d bad u98 u102

private theorem h527 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 8 = .A) → (w 3 = .A) → (¬ (w 1 = .G)) → (¬ (w 5 = .C)) → (w 4 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x6
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h155 d bad x5 x0 z)
  have u67 : (¬ (Compatible (w 1) (w 3))) := fun z => h307 d bad z u90
  have u6 : (¬ (w 1 = .U)) := fun z => h61 d bad z x2 u67
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x3)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h526 d bad z u22 x0 x1 x2 x4 x6)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h167 d bad u24 x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h512 d bad u24 u28 z x0 x1)
  exact h180 d bad u25 u34 u97

private theorem h528 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 12 = .U)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (w 0 = .U) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x1 u51 u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad x5 u49 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad u49 z u118
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h291 d bad z u71 x2 x3
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  exact h49 d bad x4 u53 u64

private theorem h529 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → (w 5 = .G) → (w 1 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x3 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x3 u62
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x2
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x1 z u92
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h206 d bad u31 x3 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u25 : (¬ (w 6 = .A)) := fun z => h69 d bad x2 z u69
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h189 d bad u26 u41 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h528 d bad z x0 u99 u103 u2 x2
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x3 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x0 u51 u52)
  exact h45 d bad u2 u49 u63

private theorem h530 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 11 = .U)) → (¬ (w 11 = .A)) → (w 10 = .A) → (w 9 = .G) → (w 8 = .A) → (w 3 = .A) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad x5 x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad x3 x0 z)
  have u111 : (¬ (Compatible (w 9) (w 13))) := fun z => h342 d bad z u114
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u55 : (¬ (w 13 = .C)) := fun z => h239 d bad x4 z u111
  have u59 : (¬ (w 14 = .C)) := fun z => h243 d bad x4 z u112
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad x2 x1 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x4 u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h102 d bad x7 u60 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u85 : (¬ (Compatible (w 3) (w 13))) := fun z => h324 d bad u77 z u107 u109
  exact h132 d bad x6 u54 u85

private theorem h531 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 12 = .U)) → (w 0 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x3 x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x0 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x1 u51 u52)
  exact h45 d bad x2 u49 u63

private theorem h532 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 3 = .A) → (w 2 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h491 d bad z x2
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h527 d bad z x0 x1 u8 u23 u20 x3
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h416 d bad u8 z u39 u7)
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z u40 u62
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad u40 z u108
  have u34 : (¬ (w 8 = .U)) := fun z => h404 d bad x1 u40 z x3
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h20 d bad z u34
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z u6
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u50 : (¬ (w 12 = .U)) := fun z => h530 d bad z u46 u45 u41 u40 x0 x1 x2
  have u24 : (¬ (w 5 = .G)) := fun z => h529 d bad u50 z u6 u40
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h169 d bad u22 u41 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h108 d bad x1 u22 z)
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u28 : (¬ (w 6 = .G)) := fun z => h86 d bad x2 z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 u28 z)
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h186 d bad u27 u40 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h531 d bad z u50 u2 u40
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad u6 u49 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad u49 z u118
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h290 d bad z u71 u94 u98
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  exact h49 d bad u2 u53 u64

private theorem h533 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (w 13 = .A) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → (w 14 = .C) → (¬ (w 5 = .U)) → (w 3 = .A) → (¬ (w 5 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x5 x7 x0)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h441 d bad x5 x6 z x0 x8)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u101 : (Compatible (w 6) (w 14)) := Classical.byContradiction (fun z => h199 d bad u28 x4 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h209 d bad u30 x1 z)
  exact h337 d bad u101 u104 x2 x3

private theorem h534 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x3
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h391 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h491 d bad z x0
  have u14 : (¬ (w 3 = .U)) := fun z => h522 d bad z x0 x1 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x2 x1)
  have u33 : (¬ (w 8 = .A)) := fun z => h532 d bad z u13 x0 x3
  have u6 : (¬ (w 1 = .U)) := fun z => h21 d bad z u33
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u40 : (¬ (w 9 = .G)) := fun z => h404 d bad u13 z u34 x3
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h416 d bad u8 u40 z u7)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z u39 u62
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h155 d bad u20 u39 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad u39 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h128 d bad u13 u42 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h523 d bad z u84 u5 u90 u39
  have u60 : (¬ (w 14 = .G)) := fun z => h524 d bad z u50 u52 u42 u39
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad u39 u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad u1 z u64
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad u34 u49 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h533 d bad z u53 u107 u109 u59 u22 u13 u23 x3)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad u24 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h167 d bad u24 u39 z)
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h175 d bad u24 u59 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u100 : (¬ (Compatible (w 6) (w 13))) := fun z => h334 d bad u95 z u107 u109
  have u25 : (¬ (w 6 = .A)) := fun z => h180 d bad z u34 u97
  have u26 : (¬ (w 6 = .U)) := fun z => h193 d bad z u53 u100
  exact h7 d bad u25 u26 u27 u28

private theorem h535 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x0 x1 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h352 d bad z x2 u11
  have u14 : (¬ (w 3 = .U)) := fun z => h418 d bad z x2 u11
  exact h4 d bad u13 u14 x1 x0

private theorem h536 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 12 = .A) → (w 9 = .C) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad x1 z u118
  have u83 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h127 d bad x3 x2 z)
  have u66 : (¬ (Compatible (w 1) (w 2))) := fun z => h303 d bad z u83
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x2 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x2 u70
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x2 u62
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x3 u72
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x4
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad x2 x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h139 d bad x3 u59 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u2 : (¬ (w 0 = .U)) := fun z => h45 d bad z x1 u63
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u6 : (¬ (w 1 = .U)) := fun z => h515 d bad u1 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h56 d bad u5 z u66
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad u34 x1 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u91 : (¬ (Compatible (w 4) (w 13))) := fun z => h330 d bad u86 z u107 u109
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  exact h157 d bad u18 u53 u91

private theorem h537 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (w 9 = .C) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u83 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h127 d bad x2 x1 z)
  have u66 : (¬ (Compatible (w 1) (w 2))) := fun z => h303 d bad z u83
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x1 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x1 u70
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x1 u62
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x2 u72
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x3
  have u46 : (¬ (w 11 = .U)) := fun z => h257 d bad z x0 u116
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad x0 z u118
  have u58 : (¬ (w 14 = .U)) := fun z => h268 d bad x0 z u119
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u48 : (¬ (w 11 = .G)) := fun z => h536 d bad z x0 x1 x2 x3
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h242 d bad x1 u60 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u42 : (¬ (w 10 = .U)) := fun z => h249 d bad z x0 u114
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad u2 z
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h49 d bad u2 u53 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h57 d bad u6 z u66
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad u6 x0 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x3)
  have u76 : (¬ (Compatible (w 2) (w 10))) := fun z => h288 d bad u64 u71 z u83
  exact h97 d bad u10 u41 u76

private theorem h538 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 13 = .C)) → (¬ (w 13 = .U)) → (¬ (w 11 = .G)) → (¬ (w 12 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x2 x1 x0)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h498 d bad x1 x0 z x3)
  have u50 : (¬ (w 12 = .U)) := fun z => h265 d bad z u53 u118
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad x4 u50 z u52)
  exact h270 d bad u51 u60 u119

private theorem h539 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 11 = .G)) → (¬ (w 12 = .A)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x0 u117
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x0 u118
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 x1
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad x2 u50 u51 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h505 d bad u52 z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x3 x4)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  exact h12 d bad u45 u46 u47 x1

private theorem h540 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad x0 z
  exact h12 d bad u45 u46 x1 x2

private theorem h541 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → (w 9 = .C) → False := by
  intro x0 x1 x2
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x2 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x2 u62
  have u2 : (¬ (w 0 = .U)) := fun z => h540 d bad z x0 x1
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  exact h12 d bad u45 u46 x0 x1

private theorem h542 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .G)) → (¬ (w 12 = .A)) → (Compatible (w 3) (w 9)) → (w 9 = .C) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u66 : (¬ (Compatible (w 1) (w 2))) := fun z => h303 d bad z x2
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x3 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x3 u70
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x3 u62
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x5
  have u56 : (¬ (w 13 = .G)) := fun z => h539 d bad z x0 x1 u3 u4
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h541 d bad z x0 x3)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h242 d bad x3 u60 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad x1 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h538 d bad u56 u55 z x0 x1)
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z u50 u114
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h515 d bad u1 z
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 u54 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h56 d bad u5 z u66
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad u5 u50 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x4 x5)
  have u76 : (¬ (Compatible (w 2) (w 10))) := fun z => h288 d bad u64 u71 z x2
  exact h96 d bad u9 u42 u76

private theorem h543 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x1 u72
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x2
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x0 u62
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x0 u70
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x0 z u108
  have u83 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h127 d bad x1 x0 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u66 : (¬ (Compatible (w 1) (w 2))) := fun z => h303 d bad z u83
  have u49 : (¬ (w 12 = .A)) := fun z => h537 d bad z x0 x1 x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h542 d bad z u49 u83 x0 u11 x2)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad x0 u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h139 d bad x1 u59 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u1 : (¬ (w 0 = .A)) := fun z => h44 d bad z u50 u63
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad u2 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h57 d bad u6 z u66
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u91 : (¬ (Compatible (w 4) (w 13))) := fun z => h330 d bad u86 z u107 u109
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad u10 z)
  exact h156 d bad u17 u54 u91

private theorem h544 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 5 = .G)) → (¬ (w 5 = .A)) → (w 8 = .A) → (w 9 = .G) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h467 d bad x0 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x2 u22 z x1)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad u23 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h166 d bad u23 x4 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h111 d bad x5 u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u26 : (¬ (w 6 = .U)) := fun z => h181 d bad z x3 u97
  have u25 : (¬ (w 6 = .A)) := fun z => h85 d bad x0 z u73
  exact h7 d bad u25 u26 u27 u28

private theorem h545 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 14 = .C) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h543 d bad z x2 x3
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x2 u72
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x3
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h41 d bad x0 z u62
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad x0 z
  have u38 : (¬ (w 9 = .U)) := fun z => h225 d bad z u41 u108
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z u40 u105
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h243 d bad u40 x1 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z u114
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  have u24 : (¬ (w 5 = .G)) := fun z => h529 d bad u50 z u6 u40
  have u10 : (¬ (w 2 = .U)) := fun z => h544 d bad z u24 u21 u33 u40 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x3)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h57 d bad u6 u9 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h149 d bad u18 u33 z)
  exact h304 d bad u66 u89

private theorem h546 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (w 2 = .A) → (¬ (w 5 = .U)) → (w 8 = .U) → (w 9 = .G) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 x2 z x0)
  have u26 : (¬ (w 6 = .U)) := fun z => h458 d bad z x2 x1 x0 x5
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad u23 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h166 d bad u23 x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  exact h180 d bad u25 x3 u97

private theorem h547 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 1 = .A) → (w 9 = .G) → (w 10 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x0 z u92
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h206 d bad u31 x4 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad x1 x2 z u103
  have u26 : (¬ (w 6 = .U)) := fun z => h68 d bad x3 z u69
  have u25 : (¬ (w 6 = .A)) := fun z => h188 d bad z x5 u99
  exact h7 d bad u25 u26 u27 u28

private theorem h548 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h543 d bad z x1 x2
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x1 u72
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x2
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h283 d bad z x0
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u2 : (¬ (w 0 = .U)) := fun z => h545 d bad z u59 x1 x2
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h40 d bad u1 z u62
  have u6 : (¬ (w 1 = .U)) := fun z => h515 d bad u1 z
  have u37 : (¬ (w 9 = .A)) := fun z => h224 d bad z u42 u108
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z u40 u105
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h243 d bad u40 u59 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad u112 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad u5 u50 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 u54 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h547 d bad z u64 u71 u5 u40 u42
  have u9 : (¬ (w 2 = .A)) := fun z => h546 d bad u24 z u22 u34 u40 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad u10 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h56 d bad u5 u10 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h148 d bad u17 u34 z)
  exact h304 d bad u66 u89

private theorem h549 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h56 d bad x0 x1 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h148 d bad u17 u34 z)
  exact h304 d bad u66 u89

private theorem h550 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (¬ (w 5 = .G)) → (w 2 = .U) → (w 3 = .G) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h549 d bad z x2
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x0 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x4 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  exact h544 d bad x2 x1 u21 u33 x0 x3

private theorem h551 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u68 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h67 d bad x1 x0 z)
  have u102 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h203 d bad u32 u35 z)
  exact h310 d bad u68 u102

private theorem h552 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 9 = .U) → False := by
  intro x0 x1
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad x1 z u108
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z x1 u62
  have u3 : (¬ (w 0 = .C)) := fun z => h280 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h282 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h553 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h260 d bad z x0 u117
  have u57 : (¬ (w 14 = .A)) := fun z => h273 d bad x0 z u120
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x1 x2)
  exact h33 d bad u46 u57

private theorem h554 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (Compatible (w 9) (w 14)) → (¬ (w 11 = .C)) → (Compatible (w 4) (w 9)) → (w 1 = .G) → (¬ (w 11 = .G)) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad x1 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad x1 z
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z x2 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z x2 x5
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x0 z)
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h131 d bad x6 u43 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u56 : (¬ (w 13 = .G)) := fun z => h254 d bad u43 z u115
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h498 d bad z u56 x2 x5)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad x4 u51 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad x0 u55 z)
  exact h289 d bad u64 u71 u84 x3

private theorem h555 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad x0 z)
  have u61 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h38 d bad x0 x1 z)
  have u106 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h218 d bad u35 u44 z)
  exact h284 d bad u61 u106

private theorem h556 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (w 2 = .U) → (¬ (w 11 = .G)) → (¬ (w 9 = .C)) → (w 3 = .G) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h467 d bad x1 z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h550 d bad z x0 x1 x4 x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h416 d bad z u40 x3 x5)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad u8 z)
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h123 d bad x4 u35 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u37 : (¬ (w 9 = .A)) := fun z => h93 d bad x1 z u75
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z x3 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h152 d bad u17 u38 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u23 : (¬ (w 5 = .C)) := fun z => h551 d bad z u8
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 x0)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad u21 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h164 d bad u21 u38 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u28 : (¬ (w 6 = .G)) := fun z => h183 d bad z u35 u97
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u47 : (¬ (w 11 = .C)) := fun z => h552 d bad z u38
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 x2
  have u54 : (¬ (w 13 = .U)) := fun z => h553 d bad z u47 x2
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z u8
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h554 d bad u4 z u47 u90 u8 x2 x4
  have u57 : (¬ (w 14 = .A)) := fun z => h241 d bad u38 z u112
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 x2)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h172 d bad u21 u58 z)
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u51 : (¬ (w 12 = .C)) := fun z => h47 d bad u4 z u63
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h538 d bad z u55 u54 x2 u49)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h194 d bad u27 u56 z)
  exact h334 d bad u95 u100 u107 u109

private theorem h557 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 9 = .G)) → (w 2 = .U) → (¬ (w 11 = .G)) → (¬ (w 9 = .C)) → (w 3 = .G) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h556 d bad z x1 x2 x3 x4 x5)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad u24 z u92
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h119 d bad x4 u31 z)
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u26 : (¬ (w 6 = .U)) := fun z => h144 d bad u17 z u88
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h416 d bad z x0 x3 x5)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad u8 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z u8
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h123 d bad x4 u35 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u37 : (¬ (w 9 = .A)) := fun z => h93 d bad x1 z u75
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z x3 x0)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h152 d bad u17 u38 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h552 d bad z u38
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 x2
  have u54 : (¬ (w 13 = .U)) := fun z => h553 d bad z u47 x2
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h554 d bad u4 z u47 u90 u8 x2 x4
  have u57 : (¬ (w 14 = .A)) := fun z => h241 d bad u38 z u112
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 x2)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u101 : (Compatible (w 6) (w 14)) := Classical.byContradiction (fun z => h196 d bad u25 u58 z)
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u51 : (¬ (w 12 = .C)) := fun z => h47 d bad u4 z u63
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h538 d bad z u55 u54 x2 u49)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h210 d bad u31 u56 z)
  exact h337 d bad u101 u104 u107 u109

private theorem h558 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 11 = .G)) → (¬ (w 9 = .C)) → (w 3 = .G) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h549 d bad z x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h556 d bad z x0 x1 x2 x3 x4)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad u24 z u92
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h119 d bad x3 u31 z)
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u26 : (¬ (w 6 = .U)) := fun z => h144 d bad u17 z u88
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h557 d bad z x0 x1 x2 x3 x4)
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z u40 u105
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h206 d bad u31 u40 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x4 u8)
  exact h69 d bad u6 u25 u69

private theorem h559 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad x0 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h57 d bad x0 x1 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h149 d bad u18 u33 z)
  exact h304 d bad u66 u89

private theorem h560 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 2 = .A) → (w 3 = .G) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h559 d bad z x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x0 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x3 u8)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h546 d bad z x1 u22 u34 x0 x2)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad u24 z u92
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h119 d bad x2 u31 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h206 d bad u31 x0 z)
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u25 : (¬ (w 6 = .A)) := fun z => h145 d bad u18 z u88
  have u26 : (¬ (w 6 = .U)) := fun z => h68 d bad u5 z u69
  exact h7 d bad u25 u26 u27 u28

private theorem h561 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 8) (w 12)) → (w 13 = .G) → (Compatible (w 9) (w 11)) → (w 14 = .A) → (¬ (w 5 = .C)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h163 d bad z x0 u92
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h194 d bad x0 x2 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x6 z x5 u24)
  have u95 : (¬ (Compatible (w 5) (w 14))) := fun z => h334 d bad z u100 x1 x3
  exact h173 d bad u22 x4 u95

private theorem h562 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 6 = .C)) → (w 9 = .A) → (w 8 = .C) → False := by
  intro x0 x1 x2 x3
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h165 d bad x0 x2 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h394 d bad x0 z x1)
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  exact h183 d bad u28 x3 u97

private theorem h563 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x1
  have u11 : (¬ (w 2 = .C)) := fun z => h82 d bad z x0 u72
  have u39 : (¬ (w 9 = .C)) := fun z => h543 d bad z x0 x1
  have u48 : (¬ (w 11 = .G)) := fun z => h548 d bad z x0 x1
  have u10 : (¬ (w 2 = .U)) := fun z => h558 d bad z u48 u39 x0 u7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad u9 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z u9
  have u40 : (¬ (w 9 = .G)) := fun z => h560 d bad z u9 x0 u7
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h416 d bad z u40 u39 u7)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad u8 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h551 d bad z u8
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z u8
  have u82 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h123 d bad x0 u35 z)
  have u75 : (¬ (Compatible (w 2) (w 9))) := fun z => h322 d bad z u82
  have u38 : (¬ (w 9 = .U)) := fun z => h92 d bad u9 z u75
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad u37 z u108
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h153 d bad u18 u37 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h554 d bad u4 z u47 u90 u8 u48 x0
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u54 : (¬ (w 13 = .U)) := fun z => h553 d bad z u47 u48
  have u58 : (¬ (w 14 = .U)) := fun z => h240 d bad u37 z u112
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad u37 u46 z)
  have u63 : (¬ (Compatible (w 0) (w 12))) := fun z => h286 d bad z u109
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u51 : (¬ (w 12 = .C)) := fun z => h47 d bad u4 z u63
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h538 d bad z u55 u54 u48 u49)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h561 d bad z u107 u56 u109 u57 u23 u21
  have u22 : (¬ (w 5 = .U)) := fun z => h562 d bad z u27 u37 u35
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h119 d bad x0 u31 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h210 d bad u31 u56 z)
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u101 : (¬ (Compatible (w 6) (w 14))) := fun z => h337 d bad z u104 u107 u109
  have u26 : (¬ (w 6 = .U)) := fun z => h197 d bad z u57 u101
  have u25 : (¬ (w 6 = .A)) := fun z => h145 d bad u18 z u88
  exact h7 d bad u25 u26 u27 u28

private theorem h564 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 14 = .A) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z x1 u119
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x3)
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x2 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x2 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x2 z u70
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x0 u117
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x0 u118
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad x0 z u120
  have u85 : (Compatible (w 3) (w 13)) := Classical.byContradiction (fun z => h134 d bad u15 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h539 d bad x0 u48 u49 u3 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u38 : (¬ (w 9 = .U)) := fun z => h241 d bad z x1 u112
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z u37 u90
  have u58 : (¬ (w 14 = .U)) := fun z => h240 d bad u37 z u112
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x3)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h101 d bad u10 x1 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad u37 u46 z)
  exact h324 d bad u77 u85 u107 u109

private theorem h565 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 14 = .A) → (w 5 = .G) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h564 d bad z x1 x3 x4
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z x1 u119
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x4
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x4)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h110 d bad u15 x2 z)
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x2 z u92
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x3 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x3
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x0 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x0 z u108
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z x0 u90
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x4)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u25 : (¬ (w 6 = .A)) := fun z => h85 d bad u10 z u73
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h171 d bad x2 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h498 d bad z u56 u47 u48)
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h267 d bad z u55 u118
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h185 d bad u26 x0 z)
  have u71 : (¬ (Compatible (w 1) (w 12))) := fun z => h290 d bad u64 z u94 u98
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  exact h79 d bad x3 u51 u71

private theorem h566 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 14 = .A) → (w 5 = .G) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x3)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h110 d bad u15 x1 z)
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x1 z u92
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x2 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x2 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x2 z u70
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z x0 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z x0 u120
  have u56 : (¬ (w 13 = .G)) := fun z => h564 d bad z x0 x2 x3
  have u37 : (¬ (w 9 = .A)) := fun z => h565 d bad z x0 x1 x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u38 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u47 : (¬ (w 11 = .C)) := fun z => h552 d bad z u38
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h241 d bad u38 x0 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x3)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u26 : (¬ (w 6 = .U)) := fun z => h84 d bad u9 z u73
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h171 d bad x1 u43 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h538 d bad u56 z u54 u48 u49)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h184 d bad u25 u38 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad x2 u51 z)
  exact h290 d bad u64 u71 u94 u98

private theorem h567 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (¬ (w 13 = .G)) → (¬ (w 11 = .U)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2 x3
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z x0 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad x0 z u108
  have u47 : (¬ (w 11 = .C)) := fun z => h552 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 x3 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h498 d bad z x1 u47 u48)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z x2 u47 u48)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad x0 u45 z)
  exact h292 d bad u64 u109

private theorem h568 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (w 5 = .G) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u57 : (¬ (w 14 = .A)) := fun z => h566 d bad z x1 x2 x3
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x3)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h110 d bad u15 x1 z)
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x1 z u92
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x2 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x2 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x2 z u70
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u38 : (¬ (w 9 = .U)) := fun z => h567 d bad z x0 u46 u3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad u37 z u108
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z u37 u90
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x3)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u25 : (¬ (w 6 = .A)) := fun z => h85 d bad u10 z u73
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h171 d bad x1 u43 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h498 d bad z x0 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h267 d bad z u55 u118
  have u98 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h185 d bad u26 u37 z)
  have u71 : (¬ (Compatible (w 1) (w 12))) := fun z => h290 d bad u64 z u94 u98
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  exact h79 d bad x2 u51 u71

private theorem h569 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x2
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x2)
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x1 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x1 z u70
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u57 : (¬ (w 14 = .A)) := fun z => h566 d bad z x0 x1 x2
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h568 d bad z x0 x1 x2)
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z u56 u117
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad u56 z u120
  have u85 : (Compatible (w 3) (w 13)) := Classical.byContradiction (fun z => h134 d bad u15 u56 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h539 d bad u56 u48 u49 u3 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u37 : (¬ (w 9 = .A)) := fun z => h240 d bad z u58 u112
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u77 : (¬ (Compatible (w 2) (w 14))) := fun z => h324 d bad z u85 u107 u109
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x2)
  exact h100 d bad u9 u58 u77

private theorem h570 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x2
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x2)
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x1 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x1 z u70
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x0 u117
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x0 u118
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad x0 z u120
  have u85 : (Compatible (w 3) (w 13)) := Classical.byContradiction (fun z => h134 d bad u15 x0 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h564 d bad x0 z x1 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h539 d bad x0 u48 u49 u3 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u37 : (¬ (w 9 = .A)) := fun z => h240 d bad z u58 u112
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z u38 u90
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u77 : (¬ (Compatible (w 2) (w 14))) := fun z => h324 d bad z u85 u107 u109
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x2)
  exact h100 d bad u9 u58 u77

private theorem h571 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h570 d bad z x1 x2
  have u24 : (¬ (w 5 = .G)) := fun z => h569 d bad z x1 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x2
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x2)
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x1 u15 z)
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x1
  have u23 : (¬ (w 5 = .C)) := fun z => h551 d bad z x1
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z x0 u62
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad x0 z u108
  have u17 : (¬ (w 4 = .A)) := fun z => h152 d bad z x0 u90
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h567 d bad x0 u56 z u3)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u10 : (¬ (w 2 = .U)) := fun z => h25 d bad z u17
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x2)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z u9
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h267 d bad z u55 u118
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad x1 u51 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 x0 z)
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad u64 u71 z u103
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u28 : (¬ (w 6 = .G)) := fun z => h191 d bad z u43 u99
  have u27 : (¬ (w 6 = .C)) := fun z => h71 d bad x1 z u69
  exact h394 d bad u22 u28 u27

private theorem h572 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x1
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x1)
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h75 d bad x0 z u70
  have u67 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h63 d bad x0 u15 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h551 d bad z x0
  have u3 : (¬ (w 0 = .C)) := fun z => h555 d bad z x0
  have u40 : (¬ (w 9 = .G)) := fun z => h214 d bad u35 z u105
  have u90 : (¬ (Compatible (w 4) (w 9))) := fun z => h307 d bad u67 z
  have u24 : (¬ (w 5 = .G)) := fun z => h569 d bad z x0 x1
  have u56 : (¬ (w 13 = .G)) := fun z => h570 d bad z x0 x1
  have u38 : (¬ (w 9 = .U)) := fun z => h571 d bad z x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u34 : (¬ (w 8 = .U)) := fun z => h213 d bad z u37 u105
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad u37 z u108
  have u18 : (¬ (w 4 = .U)) := fun z => h153 d bad z u37 u90
  have u5 : (¬ (w 1 = .A)) := fun z => h20 d bad z u34
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u9 : (¬ (w 2 = .A)) := fun z => h24 d bad z u18
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x1)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u22 : (¬ (w 5 = .U)) := fun z => h467 d bad u10 z
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h498 d bad z u56 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h51 d bad u4 u55 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h267 d bad z u55 u118
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h205 d bad u30 u37 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad x0 u51 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h375 d bad u21 z u7 u5 u103)
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad u64 u71 z u103
  exact h191 d bad u28 u43 u99

private theorem h574 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h572 d bad z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x0 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h43 d bad x0 z u62
  have u40 : (¬ (w 9 = .G)) := fun z => h227 d bad z u43 u108
  exact h416 d bad u8 u40 u39 u7

private theorem h576 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 12)) → (w 9 = .C) → (w 10 = .U) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad x0 z u92
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h207 d bad u32 x3 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad x1 x2 z u103
  have u26 : (¬ (w 6 = .U)) := fun z => h68 d bad x5 z u69
  have u25 : (¬ (w 6 = .A)) := fun z => h188 d bad z x4 u99
  exact h7 d bad u25 u26 u27 u28

private theorem h577 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .C) → (w 2 = .A) → (w 8 = .U) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h163 d bad x0 z u92
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h167 d bad x0 x1 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h110 d bad x4 x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u25 : (¬ (w 6 = .A)) := fun z => h180 d bad z x3 u97
  have u26 : (¬ (w 6 = .U)) := fun z => h84 d bad x2 z u73
  exact h7 d bad u25 u26 u27 u28

private theorem h578 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 2 = .A) → (w 1 = .A) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h459 d bad z x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x2 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h577 d bad z x0 x1 u34 x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad u23 z u92
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h207 d bad u32 x0 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad x3 u32 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u26 : (¬ (w 6 = .U)) := fun z => h68 d bad x2 z u69
  have u25 : (¬ (w 6 = .A)) := fun z => h145 d bad u18 z u88
  exact h7 d bad u25 u26 u27 u28

private theorem h579 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (Compatible (w 2) (w 10)) → (w 0 = .A) → (Compatible (w 3) (w 9)) → (w 9 = .G) → (w 1 = .A) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad x2 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad x2 z
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h44 d bad x2 x0 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad x5 x0 z)
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h288 d bad z u71 x1 x3
  have u47 : (¬ (w 11 = .C)) := fun z => h231 d bad x4 z u109
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad x2 z u64
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x6)
  exact h263 d bad u48 u55 u117

private theorem h580 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 12 = .U)) → (¬ (w 12 = .G)) → (w 10 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h243 d bad x4 u59 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x1 u51 x2)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  exact h249 d bad x3 u49 u114

private theorem h581 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 9 = .G) → (w 2 = .A) → (w 1 = .A) → (¬ (w 13 = .G)) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u83 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h126 d bad x5 x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad x3 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad x0 z
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z x0
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h96 d bad x2 u42 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h579 d bad z u76 x0 u83 x1 x3 x4
  have u48 : (¬ (w 11 = .G)) := fun z => h580 d bad z u50 u52 u42 x1
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x1 u47 z)
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h138 d bad x5 u60 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u109
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad x0 z u64
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad u34 u49 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x4)
  have u91 : (¬ (Compatible (w 4) (w 13))) := fun z => h330 d bad u86 z u107 u109
  exact h157 d bad u18 u53 u91

private theorem h582 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 13 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h574 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h572 d bad z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x2
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x2)
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x2
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z x0
  have u10 : (¬ (w 2 = .U)) := fun z => h549 d bad x0 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x2)
  have u39 : (¬ (w 9 = .C)) := fun z => h578 d bad z u9 x0 u15
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h416 d bad u8 z u39 u7)
  have u1 : (¬ (w 0 = .A)) := fun z => h581 d bad z u40 u9 x0 x1 u15
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z u40 u62
  exact h1 d bad u1 u2 u3 u4

private theorem h583 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → (Compatible (w 2) (w 10)) → (w 0 = .U) → (Compatible (w 3) (w 9)) → (w 9 = .G) → (w 1 = .U) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad x2 z
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h531 d bad z x0 x2 x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x0 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad u49 z u118
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad x5 u49 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x6)
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h288 d bad z u71 x1 x3
  exact h49 d bad x2 u53 u64

private theorem h584 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (¬ (w 13 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x2
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x2)
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u8 : (¬ (w 1 = .G)) := fun z => h572 d bad z x2
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x2
  have u5 : (¬ (w 1 = .A)) := fun z => h582 d bad z x1 x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h559 d bad u6 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad u10 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z u6
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h574 d bad z x2
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x0 u62
  have u83 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h126 d bad u15 x0 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h97 d bad u10 u41 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h583 d bad z u76 u2 u83 x0 u6 x1)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad u41 u50 z)
  have u111 : (¬ (Compatible (w 9) (w 13))) := fun z => h342 d bad z u114
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h344 d bad z u114
  have u55 : (¬ (w 13 = .C)) := fun z => h239 d bad x0 z u111
  have u59 : (¬ (w 14 = .C)) := fun z => h243 d bad x0 z u112
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x1)
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h553 d bad u54 z u48)
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h156 d bad u17 u54 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x0 u47 z)
  have u86 : (¬ (Compatible (w 3) (w 14))) := fun z => h330 d bad z u91 u107 u109
  exact h138 d bad u15 u60 u86

private theorem h585 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 9 = .C) → (w 4 = .A) → (w 1 = .U) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad x0 z u92
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h207 d bad u32 x1 z)
  have u81 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad x4 u32 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u88 : (¬ (Compatible (w 4) (w 6))) := fun z => h328 d bad u81 z
  have u25 : (¬ (w 6 = .A)) := fun z => h69 d bad x3 z u69
  have u26 : (¬ (w 6 = .U)) := fun z => h144 d bad x2 z u88
  exact h7 d bad u25 u26 u27 u28

private theorem h586 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h572 d bad z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h563 d bad z x1
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h535 d bad u16 z x1)
  have u20 : (¬ (w 4 = .G)) := fun z => h106 d bad u15 z u78
  have u11 : (¬ (w 2 = .C)) := fun z => h26 d bad z u20
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x1
  have u5 : (¬ (w 1 = .A)) := fun z => h582 d bad z x0 x1
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  have u9 : (¬ (w 2 = .A)) := fun z => h559 d bad u6 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x1)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h25 d bad u10 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h467 d bad u10 z
  have u40 : (¬ (w 9 = .G)) := fun z => h584 d bad z x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h416 d bad u8 u40 z u7)
  have u23 : (¬ (w 5 = .C)) := fun z => h585 d bad z u39 u17 u6 u15
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h31 d bad u24 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h110 d bad u15 u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h179 d bad z u31 u96
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h512 d bad u24 u28 z u39 u33)
  exact h85 d bad u10 u25 u73

private theorem h587 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → False := by
  intro x0
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h490 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h572 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h574 d bad z x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h586 d bad z x0)
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z u56 u117
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad u56 z u120
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u39 : (¬ (w 9 = .C)) := fun z => h541 d bad u47 u48 z
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h416 d bad u8 z u39 u7)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h539 d bad u56 u48 u49 z u4)
  exact h42 d bad u3 u40 u62

private theorem h588 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → False := by
  intro x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  exact h27 d bad u12 x0

private theorem h589 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → False := by
  intro x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u72 : (¬ (Compatible (w 2) (w 3))) := fun z => h315 d bad z
  exact h83 d bad u12 x0 u72

private theorem h590 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → False := by
  intro x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  exact h374 d bad x0 u12

private theorem h591 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → False := by
  intro x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u78 : (¬ (Compatible (w 3) (w 4))) := fun z => h325 d bad z
  exact h107 d bad x0 u19 u78

private theorem h593 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 0 = .U) → False := by
  intro x0 x1
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x0 u117
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad x0 z u120
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h540 d bad x1 u47 z)
  exact h35 d bad u48 u59

private theorem h594 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 1 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x2 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x2 u62
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x1
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u56 : (¬ (w 13 = .G)) := fun z => h593 d bad z u2
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h154 d bad u19 x2 z)
  have u67 : (¬ (Compatible (w 1) (w 3))) := fun z => h307 d bad z u90
  have u13 : (¬ (w 3 = .A)) := fun z => h61 d bad x1 z u67
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h129 d bad u14 u41 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h243 d bad x2 u59 z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h345 d bad u112 z
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z u114
  have u54 : (¬ (w 13 = .U)) := fun z => h252 d bad u41 z u115
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad x1 u49 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h49 d bad u2 u53 z)
  exact h289 d bad u64 u71 u84 u90

private theorem h595 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 6 = .G)) → (w 1 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x3 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x3 u62
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x2
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h594 d bad z x2 x3
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h540 d bad u2 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u56 : (¬ (w 13 = .G)) := fun z => h593 d bad z u2
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h531 d bad u47 z u2 x3)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad x2 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x3 u47 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h166 d bad x0 x3 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u26 : (¬ (w 6 = .U)) := fun z => h181 d bad z u33 u97
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 x1)
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h174 d bad x0 u60 z)
  have u100 : (¬ (Compatible (w 6) (w 13))) := fun z => h334 d bad u95 z u107 u109
  exact h192 d bad u25 u54 u100

private theorem h596 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 1 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x2 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x2 u62
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x1
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h594 d bad z x1 x2
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h540 d bad u2 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u56 : (¬ (w 13 = .G)) := fun z => h593 d bad z u2
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h531 d bad u47 z u2 x2)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad x1 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x2 u47 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z x1
  have u23 : (¬ (w 5 = .C)) := fun z => h595 d bad z x0 x1 x2
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h394 d bad u22 x0 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h208 d bad u29 u54 z)
  have u101 : (Compatible (w 6) (w 14)) := Classical.byContradiction (fun z => h198 d bad u27 u60 z)
  exact h337 d bad u101 u104 u107 u109

private theorem h597 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .G) → False := by
  intro x0 x1
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h154 d bad u19 x1 z)
  have u67 : (¬ (Compatible (w 1) (w 3))) := fun z => h307 d bad z u90
  have u13 : (¬ (w 3 = .A)) := fun z => h61 d bad x0 z u67
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z x0
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h596 d bad z x0 x1)
  have u23 : (¬ (w 5 = .C)) := fun z => h162 d bad z u28 u92
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h146 d bad u19 u28 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  exact h117 d bad u14 u29 u81

private theorem h598 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 9 = .G) → False := by
  intro x0 x1
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h154 d bad u19 x1 z)
  have u67 : (¬ (Compatible (w 1) (w 3))) := fun z => h307 d bad z u90
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x1 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x1 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u14 : (¬ (w 3 = .U)) := fun z => h60 d bad u5 z u67
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u23 : (¬ (w 5 = .C)) := fun z => h162 d bad z x0 u92
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h146 d bad u19 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  exact h116 d bad u13 u30 u81

private theorem h599 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → (w 6 = .C) → (w 9 = .G) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h178 d bad x1 z u96
  have u23 : (¬ (w 5 = .C)) := fun z => h30 d bad z u32
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x2 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x2 u62
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x2 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x2 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x2
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u49 : (¬ (w 12 = .A)) := fun z => h264 d bad z x0 u118
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 x0 z)
  have u110 : (¬ (Compatible (w 9) (w 12))) := fun z => h293 d bad u64 z
  have u71 : (¬ (Compatible (w 1) (w 12))) := fun z => h507 d bad x1 u64 z u42 u22 x2 u23
  have u51 : (¬ (w 12 = .C)) := fun z => h235 d bad x2 z u110
  have u50 : (¬ (w 12 = .U)) := fun z => h76 d bad u5 z u71
  exact h13 d bad u49 u50 u51 u52

private theorem h600 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → (w 5 = .A) → (w 9 = .G) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h598 d bad z x2
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad x1 z u92
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u54 : (¬ (w 13 = .U)) := fun z => h599 d bad z u27 x2
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x2 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x2 u62
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x2 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x2 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x2
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h580 d bad z x0 u52 u42 x2
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x2 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u101 : (Compatible (w 6) (w 14)) := Classical.byContradiction (fun z => h198 d bad u27 u60 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x0 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad u34 u49 z)
  have u104 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h209 d bad u30 u53 z)
  exact h337 d bad u101 u104 u107 u109

private theorem h601 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .G) → False := by
  intro x0 x1
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h598 d bad z x1
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x1 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x1 u62
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x1 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x1 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad x0 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u54 : (¬ (w 13 = .U)) := fun z => h599 d bad z u27 x1
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h600 d bad z x0 x1)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h44 d bad u1 u50 z)
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u47 : (¬ (w 11 = .C)) := fun z => h231 d bad x1 z u109
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  exact h14 d bad u53 u54 u55 u56

private theorem h602 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 13 = .U)) → (w 9 = .G) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x2 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x2 u62
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x2 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x2 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x2
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u63 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h44 d bad u1 x0 z)
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h286 d bad u63 z
  have u47 : (¬ (w 11 = .C)) := fun z => h231 d bad x2 z u109
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  exact h14 d bad u53 x1 u55 u56

private theorem h603 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .U)) → (w 9 = .G) → False := by
  intro x0 x1
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h598 d bad z x1
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x1 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x1 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u21 : (¬ (w 5 = .A)) := fun z => h601 d bad z x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u93 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h166 d bad u23 x1 z)
  have u97 : (¬ (Compatible (w 6) (w 8))) := fun z => h332 d bad u93 z
  have u25 : (¬ (w 6 = .A)) := fun z => h180 d bad z u34 u97
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x1 z u108
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x1 u62
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h602 d bad z x0 x1
  have u48 : (¬ (w 11 = .G)) := fun z => h580 d bad z u50 u52 u42 x1
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h231 d bad x1 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u95 : (Compatible (w 5) (w 14)) := Classical.byContradiction (fun z => h174 d bad u23 u60 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x0 u55 u56)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h221 d bad u34 u49 z)
  have u100 : (Compatible (w 6) (w 13)) := Classical.byContradiction (fun z => h193 d bad u26 u53 z)
  exact h334 d bad u95 u100 u107 u109

private theorem h604 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → False := by
  intro x0
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x0 u62
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u35 : (¬ (w 8 = .C)) := fun z => h214 d bad z x0 u105
  have u43 : (¬ (w 10 = .C)) := fun z => h227 d bad x0 z u108
  have u90 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h154 d bad u19 x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h23 d bad z u35
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u67 : (¬ (Compatible (w 1) (w 3))) := fun z => h307 d bad z u90
  have u6 : (¬ (w 1 = .U)) := fun z => h597 d bad z x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u14 : (¬ (w 3 = .U)) := fun z => h60 d bad u5 z u67
  have u2 : (¬ (w 0 = .U)) := fun z => h502 d bad z u5
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z u1
  have u84 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h128 d bad u13 u42 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h603 d bad z x0)
  have u49 : (¬ (w 12 = .A)) := fun z => h264 d bad z u54 u118
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 u54 z)
  have u110 : (¬ (Compatible (w 9) (w 12))) := fun z => h293 d bad u64 z
  have u71 : (¬ (Compatible (w 1) (w 12))) := fun z => h289 d bad u64 z u84 u90
  have u51 : (¬ (w 12 = .C)) := fun z => h235 d bad x0 z u110
  have u50 : (¬ (w 12 = .U)) := fun z => h76 d bad u5 z u71
  exact h13 d bad u49 u50 u51 u52

private theorem h605 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 12 = .U)) → (¬ (w 12 = .A)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  exact h13 d bad x2 x1 u51 u52

private theorem h606 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → (w 13 = .U) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h264 d bad z x1 u118
  have u48 : (¬ (w 11 = .G)) := fun z => h605 d bad z x0 u49
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h553 d bad x1 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  exact h13 d bad u49 x0 u51 u52

private theorem h607 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 6 = .U) → (w 11 = .C) → (w 12 = .U) → False := by
  intro x0 x1 x2 x3
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h160 d bad z x1 u92
  have u29 : (¬ (w 7 = .A)) := fun z => h177 d bad x1 z u96
  have u22 : (¬ (w 5 = .U)) := fun z => h29 d bad z u29
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u8 : (¬ (w 1 = .G)) := fun z => h551 d bad u23 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h282 d bad z x2
  have u3 : (¬ (w 0 = .C)) := fun z => h280 d bad z x2
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x2 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z x0 u105
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h242 d bad x0 u60 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h207 d bad u32 x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z x3 u114
  have u5 : (¬ (w 1 = .A)) := fun z => h68 d bad z x1 u69
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  exact h515 d bad u1 u6

private theorem h608 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 11 = .C) → False := by
  intro x0 x1
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h282 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h280 d bad z x1
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z x0 u62
  have u42 : (¬ (w 10 = .U)) := fun z => h224 d bad x0 z u108
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  exact h16 d bad u1 u42

private theorem h609 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 13 = .U) → False := by
  intro x0 x1
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h606 d bad z x1)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h280 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h282 d bad z x0
  have u38 : (¬ (w 9 = .U)) := fun z => h552 d bad x0 z
  have u37 : (¬ (w 9 = .A)) := fun z => h608 d bad z x0
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z u40)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u39 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z u39 u105
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u12 u39 z)
  have u112 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h242 d bad u39 u60 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h607 d bad u39 z x0 u50
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u82 : (¬ (Compatible (w 3) (w 8))) := fun z => h322 d bad u75 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h344 d bad u112 z
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z u50 u114
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h515 d bad u1 z
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad u1 x1 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h492 d bad z u5
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h76 d bad u5 u50 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h120 d bad z u34 u82
  have u23 : (¬ (w 5 = .C)) := fun z => h576 d bad z u64 u71 u39 u42 u5
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h109 d bad u14 u21 z)
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h168 d bad u21 u42 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u98 : (¬ (Compatible (w 6) (w 9))) := fun z => h290 d bad u64 u71 u94 z
  have u27 : (¬ (w 6 = .C)) := fun z => h87 d bad u12 z u73
  have u28 : (¬ (w 6 = .G)) := fun z => h187 d bad z u39 u98
  exact h7 d bad u25 u26 u27 u28

private theorem h610 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 13 = .U) → False := by
  intro x0 x1
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u57 : (¬ (w 14 = .A)) := fun z => h273 d bad x1 z u120
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (¬ (w 11 = .A)) := fun z => h260 d bad z x1 u117
  have u47 : (¬ (w 11 = .C)) := fun z => h609 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z u48
  have u38 : (¬ (w 9 = .U)) := fun z => h567 d bad z u56 u46 u3
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h48 d bad x0 x1 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h224 d bad z u42 u108
  have u109 : (¬ (Compatible (w 9) (w 11))) := fun z => h292 d bad u64 z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z u40)
  exact h230 d bad u39 u48 u109

private theorem h611 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → False := by
  intro x0
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h260 d bad z x0 u117
  have u57 : (¬ (w 14 = .A)) := fun z => h273 d bad x0 z u120
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h606 d bad z x0)
  have u47 : (¬ (w 11 = .C)) := fun z => h609 d bad z x0
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z u48
  have u4 : (¬ (w 0 = .G)) := fun z => h283 d bad z u48
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h103 d bad u12 u59 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h567 d bad z u56 u46 u3
  have u1 : (¬ (w 0 = .A)) := fun z => h610 d bad z x0
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u37 : (¬ (w 9 = .A)) := fun z => h41 d bad u2 z u62
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad u2 z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z u40)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u39 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z u39 u105
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u12 u39 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad u39 u48 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u82 : (¬ (Compatible (w 3) (w 8))) := fun z => h322 d bad u75 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h220 d bad u33 u50 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h121 d bad z u33 u82
  have u85 : (¬ (Compatible (w 3) (w 13))) := fun z => h324 d bad u77 z u107 u109
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h132 d bad u13 x0 u85

private theorem h612 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .G) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h611 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z x1
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x1 z u117
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u46 : (¬ (w 11 = .U)) := fun z => h261 d bad z u53 u117
  have u38 : (¬ (w 9 = .U)) := fun z => h567 d bad z u56 u46 u3
  have u50 : (¬ (w 12 = .U)) := fun z => h265 d bad z u53 u118
  have u37 : (¬ (w 9 = .A)) := fun z => h41 d bad x0 z u62
  have u39 : (¬ (w 9 = .C)) := fun z => h518 d bad x1 u50 x0 z
  exact h10 d bad u37 u38 u39 u40

private theorem h613 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → False := by
  intro x0
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h611 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h283 d bad z x0
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u77 : (Compatible (w 2) (w 14)) := Classical.byContradiction (fun z => h103 d bad u12 u59 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u46 : (¬ (w 11 = .U)) := fun z => h261 d bad z u53 u117
  have u50 : (¬ (w 12 = .U)) := fun z => h265 d bad z u53 u118
  have u38 : (¬ (w 9 = .U)) := fun z => h567 d bad z u56 u46 u3
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h605 d bad x0 u50 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h612 d bad z x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h515 d bad u1 z
  have u37 : (¬ (w 9 = .A)) := fun z => h224 d bad z u42 u108
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z u40)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u39 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z u39 u105
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u12 u39 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h230 d bad u39 x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u82 : (¬ (Compatible (w 3) (w 8))) := fun z => h322 d bad u75 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h20 d bad u5 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h120 d bad z u34 u82
  have u14 : (¬ (w 3 = .U)) := fun z => h501 d bad u49 u77 u55 u56 u109 u34 z
  exact h4 d bad u13 u14 u15 u16

private theorem h614 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → False := by
  intro x0
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h611 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h40 d bad x0 z u62
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad x0 z
  have u52 : (¬ (w 12 = .G)) := fun z => h505 d bad z x0
  have u37 : (¬ (w 9 = .A)) := fun z => h224 d bad z u42 u108
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad u37 u38 z u40)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h524 d bad u60 z u52 u42 u39)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  exact h265 d bad u50 u53 u118

private theorem h615 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h611 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u75 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u12 x1 z)
  have u82 : (¬ (Compatible (w 3) (w 8))) := fun z => h322 d bad u75 z
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x1 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z x1 u105
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x1 u62
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x1 z u108
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad u2 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h21 d bad u6 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h121 d bad z u33 u82
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h541 d bad z u48 x1)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h538 d bad u56 u55 u54 u48 z)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad u6 u49 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h49 d bad u2 u53 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u79 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h108 d bad u13 x0 z)
  have u94 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h169 d bad x0 u41 z)
  have u73 : (¬ (Compatible (w 2) (w 6))) := fun z => h316 d bad z u79
  have u98 : (¬ (Compatible (w 6) (w 9))) := fun z => h290 d bad u64 u71 u94 z
  have u27 : (¬ (w 6 = .C)) := fun z => h87 d bad u12 z u73
  have u28 : (¬ (w 6 = .G)) := fun z => h187 d bad z x1 u98
  exact h394 d bad x0 u28 u27

private theorem h616 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → False := by
  intro x0
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u70 : (¬ (Compatible (w 1) (w 9))) := fun z => h314 d bad z
  have u105 : (¬ (Compatible (w 8) (w 9))) := fun z => h338 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h611 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x0 u62
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x0 u70
  have u36 : (¬ (w 8 = .G)) := fun z => h215 d bad z x0 u105
  have u44 : (¬ (w 10 = .G)) := fun z => h226 d bad x0 z u108
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h541 d bad z u48 x0)
  have u7 : (¬ (w 1 = .C)) := fun z => h22 d bad z u36
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h502 d bad u2 z
  have u64 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h49 d bad u2 u53 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h538 d bad u56 u55 u54 u48 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u21 : (¬ (w 5 = .A)) := fun z => h513 d bad z u6
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h77 d bad u6 u49 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h615 d bad z x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h30 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h162 d bad u23 z u92
  have u27 : (¬ (w 6 = .C)) := fun z => h178 d bad z u32 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h207 d bad u32 x0 z)
  have u69 : (¬ (Compatible (w 1) (w 6))) := fun z => h313 d bad z u103
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad u64 u71 z u103
  have u25 : (¬ (w 6 = .A)) := fun z => h69 d bad u6 z u69
  have u26 : (¬ (w 6 = .U)) := fun z => h189 d bad z u41 u99
  exact h7 d bad u25 u26 u27 u28

private theorem h617 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → False := by
  intro x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u66 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h58 d bad x0 u12 z)
  have u89 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h150 d bad u19 u36 z)
  exact h304 d bad u66 u89

private theorem h618 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .G)) → False := by
  intro x0
  have u7 : (¬ (w 1 = .C)) := fun z => h617 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  exact h416 d bad x0 u40 u39 u7

private theorem h619 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 8 = .C)) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  exact h23 d bad u8 x0

private theorem h621 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  exact h551 d bad x0 u8

private theorem h622 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  exact h555 d bad x0 u8

private theorem h623 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 10 = .A) → (Compatible (w 0) (w 13)) → False := by
  intro x0 x1 x2
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h225 d bad z x1 u108
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u47 : (¬ (w 11 = .C)) := fun z => h608 d bad u37 z
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h295 d bad x2 z
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad x1 z u114
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad u8 u51 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h562 d bad z x0 u37 u35
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad u21 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h205 d bad u30 u37 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x0 z)
  have u99 : (¬ (Compatible (w 6) (w 10))) := fun z => h291 d bad x2 u71 z u103
  exact h191 d bad u28 u43 u99

private theorem h624 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .A) → (Compatible (w 0) (w 13)) → False := by
  intro x0 x1
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h295 d bad x1 z
  have u38 : (¬ (w 9 = .U)) := fun z => h225 d bad z x0 u108
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad x0 z u114
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u47 : (¬ (w 11 = .C)) := fun z => h608 d bad u37 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h99 d bad u12 u43 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad u8 u51 z)
  have u83 : (¬ (Compatible (w 3) (w 9))) := fun z => h288 d bad x1 u71 u76 z
  have u14 : (¬ (w 3 = .U)) := fun z => h125 d bad z u37 u83
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h623 d bad z x0 x1)
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h87 d bad u12 u27 z)
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h71 d bad u8 u27 z)
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h313 d bad u69 z
  have u22 : (¬ (w 5 = .U)) := fun z => h108 d bad u13 z u79
  have u30 : (¬ (w 7 = .U)) := fun z => h205 d bad z u37 u103
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  exact h28 d bad u21 u30

private theorem h625 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .C) → (¬ (Compatible (w 3) (w 9))) → False := by
  intro x0 x1 x2
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h71 d bad u8 x1 z)
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h313 d bad u69 z
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h87 d bad u12 x1 z)
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h109 d bad z x0 u79
  have u37 : (¬ (w 9 = .A)) := fun z => h205 d bad u30 z u103
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  exact h124 d bad u13 u38 x2

private theorem h626 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (Compatible (w 3) (w 9))) → False := by
  intro x0 x1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h87 d bad u12 x0 z)
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h71 d bad u8 x0 z)
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h316 d bad u73 z
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h313 d bad u69 z
  have u21 : (¬ (w 5 = .A)) := fun z => h625 d bad z x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h108 d bad z u22 u79
  have u38 : (¬ (w 9 = .U)) := fun z => h204 d bad u29 z u103
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  exact h125 d bad u14 u37 x1

private theorem h627 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 0) (w 13)) → False := by
  intro x0 x1
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h624 d bad z x1
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h99 d bad u12 u43 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h295 d bad x1 z
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad u8 u51 z)
  have u83 : (¬ (Compatible (w 3) (w 9))) := fun z => h288 d bad x1 u71 u76 z
  have u27 : (¬ (w 6 = .C)) := fun z => h626 d bad z u83
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h562 d bad x0 u27 z u35
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h394 d bad x0 z u27)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h191 d bad u28 u43 z)
  have u103 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h204 d bad u29 u38 z)
  exact h291 d bad x1 u71 u99 u103

private theorem h628 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → False := by
  intro x0
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h295 d bad x0 z
  have u41 : (¬ (w 10 = .A)) := fun z => h624 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u76 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h99 d bad u12 u43 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u71 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h79 d bad u8 u51 z)
  have u83 : (¬ (Compatible (w 3) (w 9))) := fun z => h288 d bad x0 u71 u76 z
  have u27 : (¬ (w 6 = .C)) := fun z => h626 d bad z u83
  have u22 : (¬ (w 5 = .U)) := fun z => h627 d bad z x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad u21 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u97 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h183 d bad u28 u35 z)
  have u99 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h191 d bad u28 u43 z)
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h332 d bad z u97
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h291 d bad x0 u71 u99 z
  have u38 : (¬ (w 9 = .U)) := fun z => h164 d bad u21 z u93
  have u37 : (¬ (w 9 = .A)) := fun z => h205 d bad u30 z u103
  exact h10 d bad u37 u38 u39 u40

private theorem h629 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1
  have u92 : (¬ (Compatible (w 5) (w 6))) := fun z => h331 d bad z
  have u96 : (¬ (Compatible (w 6) (w 7))) := fun z => h335 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h628 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h160 d bad x0 z u92
  have u25 : (¬ (w 6 = .A)) := fun z => h176 d bad z u30 u96
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x1 z)
  have u97 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h183 d bad u28 u35 z)
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h146 d bad u19 u28 z)
  have u93 : (¬ (Compatible (w 5) (w 9))) := fun z => h332 d bad z u97
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u38 : (¬ (w 9 = .U)) := fun z => h164 d bad x0 z u93
  have u13 : (¬ (w 3 = .A)) := fun z => h116 d bad z u30 u81
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u47 : (¬ (w 11 = .C)) := fun z => h608 d bad u37 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h498 d bad u55 z u47 u48)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h158 d bad u19 u56 z)
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 u56 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h345 d bad z u115
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h240 d bad u37 z u112
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad u37 u46 z)
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h137 d bad u14 u57 z)
  exact h330 d bad u86 u91 u107 u109

private theorem h630 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → False := by
  intro x0
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h628 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h629 d bad z x0
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h562 d bad u22 x0 z u35
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h394 d bad u22 z x0)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u88 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h146 d bad u19 u28 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h225 d bad u38 z u108
  have u47 : (¬ (w 11 = .C)) := fun z => h552 d bad z u38
  have u81 : (¬ (Compatible (w 3) (w 7))) := fun z => h328 d bad z u88
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u14 : (¬ (w 3 = .U)) := fun z => h117 d bad z u29 u81
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h498 d bad u55 z u47 u48)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h158 d bad u19 u56 z)
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 u56 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h345 d bad z u115
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h241 d bad u38 z u112
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h229 d bad u38 u45 z)
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h136 d bad u13 u58 z)
  exact h330 d bad u86 u91 u107 u109

private theorem h631 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h630 d bad z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h587 d bad z)
  exact h87 d bad u12 u27 x0

private theorem h633 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h630 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h618 d bad z)
  exact h71 d bad u8 u27 x0

private theorem h635 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 5)) → False := by
  intro x0
  have u73 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h631 d bad z)
  exact h316 d bad u73 x0

private theorem h638 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 7) (w 9)) → False := by
  intro x0
  have u69 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h633 d bad z)
  exact h313 d bad u69 x0

private theorem h643 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → False := by
  intro x0
  have u24 : (¬ (w 5 = .G)) := fun z => h590 d bad z
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h638 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u62 : (¬ (Compatible (w 0) (w 9))) := fun z => h285 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h628 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h621 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h630 d bad z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x0 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h29 d bad u22 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h204 d bad u29 z u103
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u37 u62
  have u47 : (¬ (w 11 = .C)) := fun z => h608 d bad u37 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d bad z u47 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d bad z u47 u48
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h51 d bad u4 z u64
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h498 d bad u55 z u47 u48)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 u56 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h345 d bad z u115
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h222 d bad u35 u52 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h240 d bad u37 z u112
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h228 d bad u37 u46 z)
  exact h561 d bad u27 u107 u56 u109 u57 u23 x0

private theorem h644 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .U)) → False := by
  intro x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h643 d bad z)
  exact h28 d bad u21 x0

private theorem h648 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → False := by
  intro x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h643 d bad z)
  have u79 : (¬ (Compatible (w 3) (w 5))) := fun z => h635 d bad z
  exact h109 d bad x0 u21 u79

private theorem h652 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → False := by
  intro x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h644 d bad z)
  have u103 : (¬ (Compatible (w 7) (w 9))) := fun z => h638 d bad z
  exact h205 d bad u30 x0 u103

private theorem h653 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → False := by
  intro x0
  have u14 : (¬ (w 3 = .U)) := fun z => h648 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h589 d bad z
  exact h4 d bad x0 u14 u15 u16

private theorem h654 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 9 = .U)) → False := by
  intro x0
  have u37 : (¬ (w 9 = .A)) := fun z => h652 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h616 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h604 d bad z
  exact h10 d bad u37 x0 u39 u40

private theorem h658 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .A) → False := by
  intro x0
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h654 d bad z)
  have u108 : (¬ (Compatible (w 9) (w 10))) := fun z => h339 d bad z
  exact h225 d bad u38 x0 u108

private theorem h659 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → False := by
  intro x0
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h654 d bad z)
  exact h552 d bad x0 u38

private theorem h663 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → False := by
  intro x0
  have u41 : (¬ (w 10 = .A)) := fun z => h658 d bad z
  exact h17 d bad x0 u41

private theorem h664 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → False := by
  intro x0
  have u47 : (¬ (w 11 = .C)) := fun z => h659 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  exact h499 d bad x0 u47 u48

private theorem h665 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → False := by
  intro x0
  have u47 : (¬ (w 11 = .C)) := fun z => h659 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  exact h496 d bad x0 u47 u48

private theorem h668 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .G)) → False := by
  intro x0
  have u2 : (¬ (w 0 = .U)) := fun z => h663 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h614 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h622 d bad z
  exact h1 d bad u1 u2 u3 x0

private theorem h669 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 10 = .C)) → False := by
  intro x0
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h668 d bad z)
  exact h19 d bad u4 x0

private theorem h670 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .C) → False := by
  intro x0
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h668 d bad z)
  have u64 : (¬ (Compatible (w 0) (w 13))) := fun z => h628 d bad z
  exact h51 d bad u4 x0 u64

private theorem h672 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → False := by
  intro x0
  have u55 : (¬ (w 13 = .C)) := fun z => h670 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h659 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  exact h498 d bad u55 x0 u47 u48

private theorem h673 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .C) → False := by
  intro x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h672 d bad z)
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  exact h266 d bad x0 u56 u118

private theorem h675 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 4) (w 13))) → False := by
  intro x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h672 d bad z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h588 d bad z)
  exact h158 d bad u19 u56 x0

private theorem h677 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 10) (w 13))) → False := by
  intro x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h672 d bad z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h669 d bad z)
  exact h254 d bad u43 u56 x0

private theorem h678 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .G)) → False := by
  intro x0
  have u51 : (¬ (w 12 = .C)) := fun z => h673 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h665 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h664 d bad z
  exact h13 d bad u49 u50 u51 x0

private theorem h680 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 14)) → False := by
  intro x0
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h677 d bad z)
  exact h345 d bad x0 u115

private theorem h682 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 8) (w 12))) → False := by
  intro x0
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h678 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h619 d bad z)
  exact h222 d bad u35 u52 x0

private theorem h683 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 14 = .A) → False := by
  intro x0
  have u112 : (¬ (Compatible (w 9) (w 14))) := fun z => h680 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h654 d bad z)
  exact h241 d bad u38 x0 u112

private theorem h685 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → False := by
  intro x0
  have u57 : (¬ (w 14 = .A)) := fun z => h683 d bad z
  exact h33 d bad x0 u57

private theorem h687 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → False := by
  intro x0
  have u46 : (¬ (w 11 = .U)) := fun z => h685 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h659 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h613 d bad z
  exact h12 d bad x0 u46 u47 u48

private theorem h688 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → False := by
  intro x0
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h687 d bad z)
  exact h32 d bad u45 x0

private theorem h689 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 9) (w 11))) → False := by
  intro x0
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h687 d bad z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h654 d bad z)
  exact h229 d bad u38 u45 x0

private theorem h691 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 3) (w 14))) → False := by
  intro x0
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h688 d bad z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h653 d bad z)
  exact h136 d bad u13 u58 x0

private theorem h693 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : False := by
  have u86 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h691 d bad z)
  have u109 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h689 d bad z)
  have u91 : (Compatible (w 4) (w 13)) := Classical.byContradiction (fun z => h675 d bad z)
  have u107 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h682 d bad z)
  exact h330 d bad u86 u91 u107 u109

theorem law {w : Sequence 15} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) := h693 d
#print axioms law
end Port02
