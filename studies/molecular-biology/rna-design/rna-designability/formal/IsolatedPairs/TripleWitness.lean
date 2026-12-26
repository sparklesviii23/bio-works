import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
open RNA
namespace TripleWitness
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 26))
def target : SecondaryStructure 26 := RivalList.make [edge! 0 2, edge! 3 21, edge! 4 19, edge! 5 7, edge! 8 18, edge! 10 17, edge! 11 13, edge! 14 16, edge! 22 25] (by decide)
private theorem h1 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h5 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 4 = .A)) → (¬ (w 4 = .U)) → (¬ (w 4 = .C)) → (¬ (w 4 = .G)) → False := fun a b c d => by cases eq : w 4 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h9 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (¬ (w 8 = .C)) → (¬ (w 8 = .G)) → False := fun a b c d => by cases eq : w 8 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h10 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .A)) → (¬ (w 9 = .U)) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := fun a b c d => by cases eq : w 9 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h11 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 10 = .A)) → (¬ (w 10 = .U)) → (¬ (w 10 = .C)) → (¬ (w 10 = .G)) → False := fun a b c d => by cases eq : w 10 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h14 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := fun a b c d => by cases eq : w 13 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h15 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → False := fun a b c d => by cases eq : w 14 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h16 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .A)) → (¬ (w 15 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → False := fun a b c d => by cases eq : w 15 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h21 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .A)) → (¬ (w 20 = .U)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → False := fun a b c d => by cases eq : w 20 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h23 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .A)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := fun a b c d => by cases eq : w 22 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h24 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .A)) → (¬ (w 23 = .U)) → (¬ (w 23 = .C)) → (¬ (w 23 = .G)) → False := fun a b c d => by cases eq : w 23 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h25 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .A)) → (¬ (w 24 = .U)) → (¬ (w 24 = .C)) → (¬ (w 24 = .G)) → False := fun a b c d => by cases eq : w 24 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h26 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 25 = .A)) → (¬ (w 25 = .U)) → (¬ (w 25 = .C)) → (¬ (w 25 = .G)) → False := fun a b c d => by cases eq : w 25 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h27 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (¬ (w 2 = .U)) → False := fun a b => b ((d.1 (edge! 0 2) (by decide) : w 2 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (¬ (w 2 = .A)) → False := fun a b => b ((d.1 (edge! 0 2) (by decide) : w 2 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 2 = .G)) → False := fun a b => b ((d.1 (edge! 0 2) (by decide) : w 2 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 2 = .C)) → False := fun a b => b ((d.1 (edge! 0 2) (by decide) : w 2 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 21 = .U)) → False := fun a b => b ((d.1 (edge! 3 21) (by decide) : w 21 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 21 = .A)) → False := fun a b => b ((d.1 (edge! 3 21) (by decide) : w 21 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 21 = .G)) → False := fun a b => b ((d.1 (edge! 3 21) (by decide) : w 21 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (¬ (w 21 = .C)) → False := fun a b => b ((d.1 (edge! 3 21) (by decide) : w 21 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (¬ (w 19 = .U)) → False := fun a b => b ((d.1 (edge! 4 19) (by decide) : w 19 = (w 4).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (¬ (w 19 = .A)) → False := fun a b => b ((d.1 (edge! 4 19) (by decide) : w 19 = (w 4).comp).trans (congrArg Nucleotide.comp a))

private theorem h37 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (¬ (w 19 = .G)) → False := fun a b => b ((d.1 (edge! 4 19) (by decide) : w 19 = (w 4).comp).trans (congrArg Nucleotide.comp a))

private theorem h38 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (¬ (w 19 = .C)) → False := fun a b => b ((d.1 (edge! 4 19) (by decide) : w 19 = (w 4).comp).trans (congrArg Nucleotide.comp a))

private theorem h39 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (¬ (w 7 = .U)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h40 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (¬ (w 7 = .A)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h41 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (¬ (w 7 = .G)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h42 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (¬ (w 7 = .C)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h43 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 18 = .U)) → False := fun a b => b ((d.1 (edge! 8 18) (by decide) : w 18 = (w 8).comp).trans (congrArg Nucleotide.comp a))

private theorem h44 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (¬ (w 18 = .A)) → False := fun a b => b ((d.1 (edge! 8 18) (by decide) : w 18 = (w 8).comp).trans (congrArg Nucleotide.comp a))

private theorem h45 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 18 = .G)) → False := fun a b => b ((d.1 (edge! 8 18) (by decide) : w 18 = (w 8).comp).trans (congrArg Nucleotide.comp a))

private theorem h46 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (¬ (w 18 = .C)) → False := fun a b => b ((d.1 (edge! 8 18) (by decide) : w 18 = (w 8).comp).trans (congrArg Nucleotide.comp a))

private theorem h47 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (¬ (w 17 = .U)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h48 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (¬ (w 17 = .A)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h49 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (¬ (w 17 = .G)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h50 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (¬ (w 17 = .C)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h51 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (¬ (w 13 = .U)) → False := fun a b => b ((d.1 (edge! 11 13) (by decide) : w 13 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h52 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (¬ (w 13 = .A)) → False := fun a b => b ((d.1 (edge! 11 13) (by decide) : w 13 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h53 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (¬ (w 13 = .G)) → False := fun a b => b ((d.1 (edge! 11 13) (by decide) : w 13 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h54 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (¬ (w 13 = .C)) → False := fun a b => b ((d.1 (edge! 11 13) (by decide) : w 13 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h55 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (¬ (w 16 = .U)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h56 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (¬ (w 16 = .A)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h57 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (¬ (w 16 = .G)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h58 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (¬ (w 16 = .C)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h59 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (¬ (w 25 = .U)) → False := fun a b => b ((d.1 (edge! 22 25) (by decide) : w 25 = (w 22).comp).trans (congrArg Nucleotide.comp a))

private theorem h60 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 25 = .A)) → False := fun a b => b ((d.1 (edge! 22 25) (by decide) : w 25 = (w 22).comp).trans (congrArg Nucleotide.comp a))

private theorem h61 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 25 = .G)) → False := fun a b => b ((d.1 (edge! 22 25) (by decide) : w 25 = (w 22).comp).trans (congrArg Nucleotide.comp a))

private theorem h62 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (¬ (w 25 = .C)) → False := fun a b => b ((d.1 (edge! 22 25) (by decide) : w 25 = (w 22).comp).trans (congrArg Nucleotide.comp a))

private theorem h63 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 1 = .U) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 1 = .A) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 8 = .U) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 8 = .A) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 8 = .G) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 8 = .C) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 18 = .U) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 18 = .A) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 18 = .G) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 18 = .C) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 20 = .U) → (¬ (Compatible (w 0) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 20 = .A) → (¬ (Compatible (w 0) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 20 = .G) → (¬ (Compatible (w 0) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 20 = .C) → (¬ (Compatible (w 0) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 21 = .U) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 21 = .A) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 21 = .G) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 21 = .C) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 23 = .U) → (¬ (Compatible (w 0) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 23 = .A) → (¬ (Compatible (w 0) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 23 = .G) → (¬ (Compatible (w 0) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 23 = .C) → (¬ (Compatible (w 0) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 24 = .U) → (¬ (Compatible (w 0) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 24 = .A) → (¬ (Compatible (w 0) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 24 = .G) → (¬ (Compatible (w 0) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 24 = .C) → (¬ (Compatible (w 0) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 25 = .U) → (¬ (Compatible (w 0) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (w 25 = .A) → (¬ (Compatible (w 0) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 25 = .G) → (¬ (Compatible (w 0) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 25 = .C) → (¬ (Compatible (w 0) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h112 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h114 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 7 = .U) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 7 = .G) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 7 = .C) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h131 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 20 = .U) → (¬ (Compatible (w 1) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h132 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 20 = .A) → (¬ (Compatible (w 1) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h133 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 20 = .G) → (¬ (Compatible (w 1) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h134 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 20 = .C) → (¬ (Compatible (w 1) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 21 = .U) → (¬ (Compatible (w 1) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 21 = .A) → (¬ (Compatible (w 1) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 21 = .G) → (¬ (Compatible (w 1) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 21 = .C) → (¬ (Compatible (w 1) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 22 = .U) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 22 = .A) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 22 = .G) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 22 = .C) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h143 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 23 = .U) → (¬ (Compatible (w 1) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 23 = .G) → (¬ (Compatible (w 1) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 23 = .C) → (¬ (Compatible (w 1) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 24 = .U) → (¬ (Compatible (w 1) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 24 = .A) → (¬ (Compatible (w 1) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 24 = .G) → (¬ (Compatible (w 1) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 24 = .C) → (¬ (Compatible (w 1) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (w 25 = .U) → (¬ (Compatible (w 1) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 25 = .A) → (¬ (Compatible (w 1) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 25 = .G) → (¬ (Compatible (w 1) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 25 = .C) → (¬ (Compatible (w 1) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 6 = .U) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 6 = .A) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 6 = .G) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 6 = .C) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h171 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 8 = .U) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 8 = .A) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 8 = .G) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 8 = .C) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 20 = .U) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 20 = .A) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 20 = .G) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 20 = .C) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 22 = .U) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 22 = .A) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 22 = .G) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 22 = .C) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 23 = .U) → (¬ (Compatible (w 2) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 23 = .A) → (¬ (Compatible (w 2) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 23 = .G) → (¬ (Compatible (w 2) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 23 = .C) → (¬ (Compatible (w 2) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .A) → (w 24 = .U) → (¬ (Compatible (w 2) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .U) → (w 24 = .A) → (¬ (Compatible (w 2) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .C) → (w 24 = .G) → (¬ (Compatible (w 2) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 24 = .C) → (¬ (Compatible (w 2) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 6 = .U) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 6 = .A) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 6 = .G) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 6 = .C) → (¬ (Compatible (w 3) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 18 = .U) → (¬ (Compatible (w 3) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 18 = .A) → (¬ (Compatible (w 3) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 18 = .G) → (¬ (Compatible (w 3) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 18 = .C) → (¬ (Compatible (w 3) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 20 = .U) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 20 = .A) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 20 = .G) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 20 = .C) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 23 = .U) → (¬ (Compatible (w 3) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 23 = .A) → (¬ (Compatible (w 3) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 23 = .G) → (¬ (Compatible (w 3) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 23 = .C) → (¬ (Compatible (w 3) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 24 = .U) → (¬ (Compatible (w 3) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 24 = .A) → (¬ (Compatible (w 3) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 24 = .G) → (¬ (Compatible (w 3) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 24 = .C) → (¬ (Compatible (w 3) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 25 = .U) → (¬ (Compatible (w 3) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 25 = .A) → (¬ (Compatible (w 3) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 25 = .G) → (¬ (Compatible (w 3) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 25 = .C) → (¬ (Compatible (w 3) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 6 = .U) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 6 = .G) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 6 = .C) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h231 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h232 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h233 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h234 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 9 = .U) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h236 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 9 = .A) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 9 = .G) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 9 = .C) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h251 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 17 = .U) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h252 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 17 = .A) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h253 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 17 = .G) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h254 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 17 = .C) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 20 = .U) → (¬ (Compatible (w 4) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 20 = .A) → (¬ (Compatible (w 4) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 20 = .G) → (¬ (Compatible (w 4) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 20 = .C) → (¬ (Compatible (w 4) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h259 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 23 = .U) → (¬ (Compatible (w 4) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 23 = .A) → (¬ (Compatible (w 4) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h261 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 23 = .G) → (¬ (Compatible (w 4) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h262 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 23 = .C) → (¬ (Compatible (w 4) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 9 = .U) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 9 = .A) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 9 = .G) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 9 = .C) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 16 = .U) → (¬ (Compatible (w 5) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h279 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 18 = .U) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h280 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 18 = .A) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h281 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 18 = .G) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h282 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 18 = .C) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h283 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 20 = .U) → (¬ (Compatible (w 5) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h284 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 20 = .A) → (¬ (Compatible (w 5) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h285 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 20 = .G) → (¬ (Compatible (w 5) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h286 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 20 = .C) → (¬ (Compatible (w 5) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h287 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 21 = .U) → (¬ (Compatible (w 5) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h288 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 21 = .A) → (¬ (Compatible (w 5) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h289 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 21 = .G) → (¬ (Compatible (w 5) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h290 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 21 = .C) → (¬ (Compatible (w 5) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h291 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h292 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h293 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h294 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h295 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 8 = .U) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h296 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 8 = .A) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h297 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 8 = .G) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h298 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 8 = .C) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h299 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 9 = .U) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h313 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 15 = .G) → (¬ (Compatible (w 6) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h315 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 18 = .U) → (¬ (Compatible (w 6) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h316 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 18 = .A) → (¬ (Compatible (w 6) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h317 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 18 = .G) → (¬ (Compatible (w 6) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h318 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 18 = .C) → (¬ (Compatible (w 6) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h319 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 19 = .U) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h320 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 19 = .A) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h321 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 19 = .G) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h322 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 19 = .C) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h323 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 20 = .U) → (¬ (Compatible (w 6) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h324 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 20 = .A) → (¬ (Compatible (w 6) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h325 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 20 = .G) → (¬ (Compatible (w 6) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h326 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 20 = .C) → (¬ (Compatible (w 6) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h327 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 21 = .U) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h328 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 21 = .A) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h329 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 21 = .G) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h330 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 21 = .C) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h331 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h332 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h333 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h334 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h335 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (w 9 = .U) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h336 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 9 = .A) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h337 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (w 9 = .G) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h338 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .G) → (w 9 = .C) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h344 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 14 = .A) → (¬ (Compatible (w 7) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h347 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (w 19 = .U) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h348 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 19 = .A) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h349 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (w 19 = .G) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h350 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .G) → (w 19 = .C) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h351 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (w 20 = .U) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h352 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 20 = .A) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h353 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (w 20 = .G) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h354 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .G) → (w 20 = .C) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h355 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (w 24 = .U) → (¬ (Compatible (w 7) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h356 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 24 = .A) → (¬ (Compatible (w 7) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h357 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (w 24 = .G) → (¬ (Compatible (w 7) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h358 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .G) → (w 24 = .C) → (¬ (Compatible (w 7) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h359 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h360 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h361 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h362 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h363 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 10 = .U) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h364 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 10 = .A) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h365 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 10 = .G) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h366 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 10 = .C) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h367 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 12 = .U) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h368 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 12 = .A) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h369 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 12 = .G) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h370 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 12 = .C) → (¬ (Compatible (w 8) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h374 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 13 = .C) → (¬ (Compatible (w 8) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h375 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 15 = .U) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h376 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 15 = .A) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h377 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 15 = .G) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h378 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 15 = .C) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h379 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 16 = .U) → (¬ (Compatible (w 8) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h380 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 16 = .A) → (¬ (Compatible (w 8) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h381 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 16 = .G) → (¬ (Compatible (w 8) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h382 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 16 = .C) → (¬ (Compatible (w 8) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h383 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 20 = .U) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h384 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 20 = .A) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h385 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 20 = .G) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h386 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 20 = .C) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h387 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 21 = .U) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h388 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 21 = .A) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h389 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 21 = .G) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h390 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 21 = .C) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h391 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 23 = .U) → (¬ (Compatible (w 8) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h392 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 23 = .A) → (¬ (Compatible (w 8) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h393 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 23 = .G) → (¬ (Compatible (w 8) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h394 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 23 = .C) → (¬ (Compatible (w 8) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h395 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h396 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h397 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h398 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h399 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 11 = .U) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h400 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 11 = .A) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h401 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 11 = .G) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h402 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 11 = .C) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h403 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 12 = .U) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h407 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 13 = .U) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h408 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 13 = .A) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h409 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 13 = .G) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h410 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 13 = .C) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h411 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 14 = .U) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h412 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 14 = .A) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h413 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 14 = .G) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h414 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 14 = .C) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h415 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 15 = .U) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h416 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 15 = .A) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h417 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 15 = .G) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h418 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 15 = .C) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h419 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 16 = .U) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h420 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 16 = .A) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h421 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 16 = .G) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h422 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 16 = .C) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h423 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 17 = .U) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h424 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 17 = .A) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h425 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 17 = .G) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h426 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 17 = .C) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h427 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 18 = .U) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h428 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 18 = .A) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h429 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 18 = .G) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h430 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 18 = .C) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h431 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 19 = .U) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h432 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 19 = .A) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h433 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 19 = .G) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h434 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 19 = .C) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h435 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 20 = .U) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h436 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 20 = .A) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h437 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 20 = .G) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h438 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 20 = .C) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h439 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 21 = .U) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h440 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 21 = .A) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h441 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 21 = .G) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h442 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 21 = .C) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h447 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 11 = .U) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h448 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 11 = .A) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h449 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 11 = .G) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h450 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 11 = .C) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h451 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 12 = .U) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h452 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 12 = .A) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h453 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 12 = .G) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h454 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 12 = .C) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h455 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 14 = .U) → (¬ (Compatible (w 10) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h456 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 14 = .A) → (¬ (Compatible (w 10) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h457 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 14 = .G) → (¬ (Compatible (w 10) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h458 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 14 = .C) → (¬ (Compatible (w 10) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h459 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 15 = .U) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h460 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 15 = .A) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h461 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 15 = .G) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h462 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 15 = .C) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h463 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 19 = .U) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h464 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 19 = .A) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h465 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 19 = .G) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h466 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 19 = .C) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h467 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (w 12 = .U) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h468 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 12 = .A) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h469 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (w 12 = .G) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h470 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 12 = .C) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h472 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 15 = .A) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h475 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (w 16 = .U) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h476 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 16 = .A) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h477 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (w 16 = .G) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h478 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 16 = .C) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h479 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (w 18 = .U) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h480 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 18 = .A) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h481 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (w 18 = .G) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h482 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 18 = .C) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h483 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 13 = .U) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h484 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 13 = .A) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h485 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 13 = .G) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h486 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 13 = .C) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h487 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 14 = .U) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h488 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 14 = .A) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h489 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 14 = .G) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h490 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 14 = .C) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h492 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 15 = .A) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h494 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 15 = .C) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h495 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 16 = .U) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h496 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 16 = .A) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h497 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 16 = .G) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h498 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 16 = .C) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h499 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 17 = .U) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h500 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 17 = .A) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h501 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 17 = .G) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h502 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 17 = .C) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h503 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .A) → (w 14 = .U) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h504 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .U) → (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h505 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .C) → (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h506 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .G) → (w 14 = .C) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h507 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .A) → (w 15 = .U) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h508 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .U) → (w 15 = .A) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h509 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .C) → (w 15 = .G) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h510 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .G) → (w 15 = .C) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h511 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .A) → (w 17 = .U) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h512 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .U) → (w 17 = .A) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h513 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .C) → (w 17 = .G) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h514 {w : Sequence 26} (d : UniqueDesigns w target) : (w 13 = .G) → (w 17 = .C) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h519 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (w 15 = .U) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h520 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (w 15 = .A) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h521 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (w 15 = .G) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h522 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (w 15 = .C) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h523 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (w 16 = .U) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h524 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (w 16 = .A) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h525 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (w 16 = .G) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h526 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (w 16 = .C) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h527 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (w 17 = .U) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h528 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (w 17 = .A) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h529 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (w 17 = .G) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h530 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (w 17 = .C) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h535 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .A) → (w 17 = .U) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h536 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .U) → (w 17 = .A) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h537 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .C) → (w 17 = .G) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h538 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .G) → (w 17 = .C) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h543 {w : Sequence 26} (d : UniqueDesigns w target) : (w 17 = .A) → (w 18 = .U) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h544 {w : Sequence 26} (d : UniqueDesigns w target) : (w 17 = .U) → (w 18 = .A) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h545 {w : Sequence 26} (d : UniqueDesigns w target) : (w 17 = .C) → (w 18 = .G) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h546 {w : Sequence 26} (d : UniqueDesigns w target) : (w 17 = .G) → (w 18 = .C) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h551 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .A) → (w 19 = .U) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h552 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .U) → (w 19 = .A) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h553 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .C) → (w 19 = .G) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h554 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .G) → (w 19 = .C) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h555 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .A) → (w 20 = .U) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h556 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .U) → (w 20 = .A) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h557 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .C) → (w 20 = .G) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h558 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .G) → (w 20 = .C) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h559 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .A) → (w 20 = .U) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h560 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .U) → (w 20 = .A) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h561 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .C) → (w 20 = .G) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h562 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .G) → (w 20 = .C) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h563 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .A) → (w 21 = .U) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h564 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .U) → (w 21 = .A) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h565 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .C) → (w 21 = .G) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h566 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .G) → (w 21 = .C) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h571 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .A) → (w 25 = .U) → (¬ (Compatible (w 19) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h572 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .U) → (w 25 = .A) → (¬ (Compatible (w 19) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h573 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .C) → (w 25 = .G) → (¬ (Compatible (w 19) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h574 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .G) → (w 25 = .C) → (¬ (Compatible (w 19) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h575 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 21 = .U) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h576 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 21 = .A) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h577 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 21 = .G) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h578 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 21 = .C) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h579 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 22 = .U) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h580 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 22 = .A) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h581 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 22 = .G) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h582 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 22 = .C) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h583 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 23 = .U) → (¬ (Compatible (w 20) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h584 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 23 = .A) → (¬ (Compatible (w 20) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h585 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 23 = .G) → (¬ (Compatible (w 20) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h586 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 23 = .C) → (¬ (Compatible (w 20) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h587 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 24 = .U) → (¬ (Compatible (w 20) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h588 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 24 = .A) → (¬ (Compatible (w 20) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h589 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 24 = .G) → (¬ (Compatible (w 20) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h590 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 24 = .C) → (¬ (Compatible (w 20) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h591 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 25 = .U) → (¬ (Compatible (w 20) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h592 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 25 = .A) → (¬ (Compatible (w 20) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h593 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 25 = .G) → (¬ (Compatible (w 20) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h594 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 25 = .C) → (¬ (Compatible (w 20) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h595 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .A) → (w 22 = .U) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h596 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .U) → (w 22 = .A) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h597 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .C) → (w 22 = .G) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h598 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .G) → (w 22 = .C) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h599 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .A) → (w 23 = .U) → (¬ (Compatible (w 21) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h600 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .U) → (w 23 = .A) → (¬ (Compatible (w 21) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h601 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .C) → (w 23 = .G) → (¬ (Compatible (w 21) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h602 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .G) → (w 23 = .C) → (¬ (Compatible (w 21) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h603 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .A) → (w 24 = .U) → (¬ (Compatible (w 21) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h604 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .U) → (w 24 = .A) → (¬ (Compatible (w 21) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h605 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .C) → (w 24 = .G) → (¬ (Compatible (w 21) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h606 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .G) → (w 24 = .C) → (¬ (Compatible (w 21) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h607 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (w 23 = .U) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h608 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 23 = .A) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h609 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 23 = .G) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h610 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 23 = .C) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h611 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (w 24 = .U) → (¬ (Compatible (w 22) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h612 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 24 = .A) → (¬ (Compatible (w 22) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h613 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 24 = .G) → (¬ (Compatible (w 22) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h614 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 24 = .C) → (¬ (Compatible (w 22) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h615 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .A) → (w 24 = .U) → (¬ (Compatible (w 23) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h616 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (w 24 = .A) → (¬ (Compatible (w 23) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h617 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (w 24 = .G) → (¬ (Compatible (w 23) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h618 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (w 24 = .C) → (¬ (Compatible (w 23) (w 24))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h619 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .A) → (w 25 = .U) → (¬ (Compatible (w 23) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h620 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (w 25 = .A) → (¬ (Compatible (w 23) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h621 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (w 25 = .G) → (¬ (Compatible (w 23) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h622 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (w 25 = .C) → (¬ (Compatible (w 23) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h623 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .A) → (w 25 = .U) → (¬ (Compatible (w 24) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h624 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .U) → (w 25 = .A) → (¬ (Compatible (w 24) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h625 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .C) → (w 25 = .G) → (¬ (Compatible (w 24) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h626 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (w 25 = .C) → (¬ (Compatible (w 24) (w 25))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h627 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 1)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 1] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h630 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 2) (w 6)) → (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 2 6, edge! 9 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h633 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 18)) → (Compatible (w 1) (w 9)) → (Compatible (w 2) (w 8)) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 0 18, edge! 1 9, edge! 2 8, edge! 19 25, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h634 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 20)) → (Compatible (w 1) (w 3)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 20, edge! 1 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h638 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 21)) → (Compatible (w 2) (w 3)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 21, edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h639 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 21)) → (Compatible (w 2) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 21, edge! 2 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h640 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 23)) → (Compatible (w 1) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 23, edge! 1 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h641 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 23)) → (Compatible (w 2) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 23, edge! 2 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h642 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 1) (w 3)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 0 24, edge! 1 3, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h643 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 1) (w 20)) → (Compatible (w 21) (w 23)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 0 24, edge! 1 20, edge! 21 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h644 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 1) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 24, edge! 1 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h645 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 1) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 24, edge! 1 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h646 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 2) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 24, edge! 2 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h647 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 24)) → (Compatible (w 2) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 24, edge! 2 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h648 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 1) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 1 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h649 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 1) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 1 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h650 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 1) (w 24)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 1 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h651 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 2) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 2 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h652 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 2) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 2 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h653 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (Compatible (w 2) (w 24)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 25, edge! 2 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h654 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 2)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 2] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h655 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 20)) → (Compatible (w 2) (w 3)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 20, edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h657 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 21)) → (Compatible (w 2) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 21, edge! 2 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h658 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 23)) → (Compatible (w 2) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 23, edge! 2 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h659 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 24)) → (Compatible (w 2) (w 20)) → (Compatible (w 21) (w 23)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 1 24, edge! 2 20, edge! 21 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h661 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 24)) → (Compatible (w 2) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 24, edge! 2 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h663 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 25)) → (Compatible (w 2) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 25, edge! 2 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h664 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 25)) → (Compatible (w 2) (w 24)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 25, edge! 2 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h665 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 4)) → (Compatible (w 19) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 4, edge! 19 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h666 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 6)) → (Compatible (w 7) (w 24)) → (Compatible (w 8) (w 23)) → (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 3 6, edge! 7 24, edge! 8 23, edge! 9 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h668 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 18)) → (Compatible (w 4) (w 17)) → (Compatible (w 8) (w 12)) → (Compatible (w 9) (w 11)) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 3 18, edge! 4 17, edge! 8 12, edge! 9 11, edge! 19 25, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h669 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 18)) → (Compatible (w 4) (w 17)) → (Compatible (w 8) (w 15)) → (Compatible (w 9) (w 14)) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 3 18, edge! 4 17, edge! 8 15, edge! 9 14, edge! 19 25, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h670 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 18)) → (Compatible (w 4) (w 17)) → (Compatible (w 8) (w 16)) → (Compatible (w 9) (w 15)) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 3 18, edge! 4 17, edge! 8 16, edge! 9 15, edge! 19 25, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h671 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h672 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 23)) → (Compatible (w 20) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 23, edge! 20 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h673 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 23)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 23, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h674 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 4) (w 23)) → (Compatible (w 5) (w 21)) → (Compatible (w 6) (w 20)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 24, edge! 4 23, edge! 5 21, edge! 6 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h675 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 4) (w 23)) → (Compatible (w 6) (w 21)) → (Compatible (w 7) (w 20)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 24, edge! 4 23, edge! 6 21, edge! 7 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h676 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 4) (w 23)) → (Compatible (w 8) (w 21)) → (Compatible (w 9) (w 20)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 24, edge! 4 23, edge! 8 21, edge! 9 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h677 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 4) (w 23)) → (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 24, edge! 4 23, edge! 9 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h678 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 20) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 24, edge! 20 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h679 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 24, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h680 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 24, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h681 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (Compatible (w 21) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 24, edge! 21 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h683 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 25, edge! 20 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h685 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 25)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 25, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h687 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 25)) → (Compatible (w 21) (w 24)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 25, edge! 21 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h690 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 5)) → (Compatible (w 7) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 5, edge! 7 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h691 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 5)) → (Compatible (w 7) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 5, edge! 7 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h693 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 6)) → (Compatible (w 7) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 6, edge! 7 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h696 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 8)) → (Compatible (w 18) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h697 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 8)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h699 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 9)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 9, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h702 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 4 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h703 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 6)) → False := by
  intro z0
  apply RivalList.ban d [edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h704 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 9)) → (Compatible (w 6) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 9, edge! 6 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h708 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 16)) → (Compatible (w 6) (w 15)) → (Compatible (w 7) (w 14)) → (Compatible (w 8) (w 13)) → (Compatible (w 9) (w 12)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 5 16, edge! 6 15, edge! 7 14, edge! 8 13, edge! 9 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h710 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 18)) → (Compatible (w 6) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 18, edge! 6 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h711 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 18)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 18, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h712 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 18)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 18, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h713 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 5) (w 20)) → (Compatible (w 6) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 20, edge! 6 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h715 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 6) (w 7)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h717 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 6) (w 18)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 18, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h718 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 6) (w 18)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 18, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h719 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 6) (w 20)) → (Compatible (w 7) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 20, edge! 7 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h720 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 8) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h721 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 8) (w 10)) → (Compatible (w 17) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 10, edge! 17 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h722 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 8) (w 20)) → (Compatible (w 9) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 20, edge! 9 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h724 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 10)) → False := by
  intro z0
  apply RivalList.ban d [edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h725 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 11)) → (Compatible (w 12) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 11, edge! 12 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h726 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 11)) → (Compatible (w 13) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 11, edge! 13 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h728 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 12)) → (Compatible (w 13) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 12, edge! 13 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h730 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h731 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 14)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 14, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h732 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 14)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 14, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h733 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 15)) → (Compatible (w 10) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 15, edge! 10 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h734 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 15)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 15, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h736 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 16)) → (Compatible (w 10) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 16, edge! 10 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h737 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 17)) → False := by
  intro z0
  apply RivalList.ban d [edge! 9 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h738 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 9 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h739 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 20)) → (Compatible (w 10) (w 19)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 14)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 9 20, edge! 10 19, edge! 11 18, edge! 12 14, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h740 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 20)) → (Compatible (w 18) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 9 20, edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h742 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 10) (w 11)) → (Compatible (w 13) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 11, edge! 13 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h743 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 10) (w 12)) → (Compatible (w 13) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 12, edge! 13 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h745 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 10) (w 14)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 14, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h746 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 10) (w 15)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 15, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h747 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 11) (w 12)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h748 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h751 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 16, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h752 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 11) (w 16)) → (Compatible (w 13) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 16, edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h753 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 11) (w 16)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 16, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h754 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 12) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h756 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 12) (w 16)) → (Compatible (w 13) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 16, edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h757 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 12) (w 16)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 16, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h758 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 14) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 14 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h759 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 15) (w 16)) → False := by
  intro z0
  apply RivalList.ban d [edge! 15 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h760 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 19) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h761 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 21)) → False := by
  intro z0
  apply RivalList.ban d [edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h762 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 23)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 20 23, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h763 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 24)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 20 24, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h764 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 24)) → (Compatible (w 21) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 20 24, edge! 21 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h765 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 25)) → (Compatible (w 21) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 20 25, edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h767 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 25)) → (Compatible (w 21) (w 24)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 20 25, edge! 21 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h768 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 22) (w 23)) → False := by
  intro z0
  apply RivalList.ban d [edge! 22 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h769 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 22) (w 24)) → False := by
  intro z0
  apply RivalList.ban d [edge! 22 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h770 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 23) (w 24)) → False := by
  intro z0
  apply RivalList.ban d [edge! 23 24] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h771 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 23) (w 25)) → False := by
  intro z0
  apply RivalList.ban d [edge! 23 25] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h772 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 24) (w 25)) → False := by
  intro z0
  apply RivalList.ban d [edge! 24 25] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h774 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u2 : (¬ (w 0 = .U)) := fun z => h64 d z x0 u105
  have u10 : (¬ (w 2 = .U)) := fun z => h107 d x0 z u116
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x2 x1)
  exact h27 d u1 u10

private theorem h775 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .C) → (w 25 = .G) → (Compatible (w 2) (w 24)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x2
  have u7 : (¬ (w 1 = .C)) := fun z => h153 d z x1 u127
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x2
  have u3 : (¬ (w 0 = .C)) := fun z => h105 d z x1 u115
  have u4 : (¬ (w 0 = .G)) := fun z => h106 d z x0 u115
  have u8 : (¬ (w 1 = .G)) := fun z => h154 d z x0 u127
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z u4 u3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 u8)
  have u1 : (¬ (w 0 = .A)) := fun z => h63 d z u6 u105
  have u9 : (¬ (w 2 = .A)) := fun z => h108 d u6 z u116
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  exact h28 d u2 u9

private theorem h776 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (Compatible (w 2) (w 20)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x5
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x5
  have u1 : (¬ (w 0 = .A)) := fun z => h63 d z x0 u105
  have u9 : (¬ (w 2 = .A)) := fun z => h108 d x0 z u116
  have u101 : (¬ (w 25 = .A)) := fun z => h152 d x0 z x7
  have u97 : (¬ (w 24 = .A)) := fun z => h148 d x0 z x6
  have u85 : (¬ (w 21 = .A)) := fun z => h136 d x0 z u123
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 x4 z)
  have u87 : (¬ (w 21 = .C)) := fun z => h94 d u4 z u112
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x3 u16)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z x9
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x8
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 x2 z)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d u89 u90 z x1)
  exact h613 d u91 u100 u242

private theorem h777 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (¬ (w 22 = .G)) → (¬ (w 23 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (Compatible (w 2) (w 20)) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x5
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x5
  have u86 : (¬ (w 21 = .U)) := fun z => h135 d x0 z u123
  have u94 : (¬ (w 23 = .U)) := fun z => h143 d x0 z x6
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d x0 z x7
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h774 d x0 z x4)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u87 : (¬ (w 21 = .C)) := fun z => h94 d u4 z u112
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x3 u16)
  have u93 : (¬ (w 23 = .A)) := fun z => h212 d u14 z x8
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d u14 z x9
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h24 d u93 u94 x2 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u91 : (¬ (w 22 = .C)) := fun z => h609 d z u96 u241
  exact h23 d u89 u90 u91 x1

private theorem h778 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 23 = .G)) → (¬ (w 0 = .G)) → (¬ (w 23 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 21))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 3) (w 23))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h212 d x0 z x7
  have u2 : (¬ (w 0 = .U)) := fun z => h92 d z u85 x5
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z x3 x1)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x4 x2)
  exact h95 d u1 u94 x6

private theorem h779 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 3 = .G)) → (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (¬ (w 23 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 21))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u96 : (¬ (w 23 = .G)) := fun z => h609 d x0 z u241
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x0 z u242
  have u14 : (¬ (w 3 = .U)) := fun z => h778 d z u96 x2 x4 x6 x7 x8 x10
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x5 x1)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x11
  have u1 : (¬ (w 0 = .A)) := fun z => h91 d z u86 x7
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x3 u100)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x6 x2)
  exact h100 d u2 u97 x9

private theorem h780 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .A) → (¬ (w 3 = .G)) → (¬ (w 0 = .G)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 21))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u2 : (¬ (w 0 = .U)) := fun z => h104 d z x0 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z x0 x7
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x4 x2)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x3 x1)
  have u86 : (¬ (w 21 = .U)) := fun z => h91 d u1 z x5
  exact h31 d u13 u86

private theorem h781 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .G) → (Compatible (w 2) (w 20)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x1
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x1
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z x2
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x2
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x3
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x3
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x4
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x4
  have u3 : (¬ (w 0 = .C)) := fun z => h105 d z x0 u115
  have u7 : (¬ (w 1 = .C)) := fun z => h153 d z x0 u127
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z x0 x7
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z x0 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z x0 u245
  have u103 : (¬ (w 25 = .C)) := fun z => h775 d z x0 x4
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u6 : (¬ (w 1 = .U)) := fun z => h776 d z u92 u99 u15 u3 x1 u126 u127 x6 x7
  have u5 : (¬ (w 1 = .A)) := fun z => h777 d z u92 u95 u15 u3 x1 u125 u127 x5 x7
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d u8 z u116
  have u87 : (¬ (w 21 = .C)) := fun z => h138 d u8 z u123
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u91 : (¬ (w 22 = .C)) := fun z => h779 d z u16 u4 u99 u95 u15 u3 u112 u113 u114 x5 x6
  have u101 : (¬ (w 25 = .A)) := fun z => h780 d z u16 u4 u15 u3 u112 u115 x7
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h103 d z u102 u115
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 x7
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (¬ (w 21 = .A)) := fun z => h92 d u2 z u112
  exact h32 d u14 u85

private theorem h782 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 21))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x3
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d x0 z x8
  have u2 : (¬ (w 0 = .U)) := fun z => h92 d z u85 x4
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x1 x2)
  have u102 : (¬ (w 25 = .U)) := fun z => h103 d u1 z x6
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h26 d u101 u102 z x3)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u96 : (¬ (w 23 = .G)) := fun z => h622 d z u103 u244
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h778 d x0 u96 x2 z x1 x4 x5 x7)
  exact h610 d u92 u95 u241

private theorem h783 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .C) → (¬ (w 3 = .A)) → (¬ (w 1 = .U)) → (¬ (w 3 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u8 : (¬ (w 1 = .G)) := fun z => h154 d z x0 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z x0 x7
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d x4 x2 z u8)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d x1 x3 z u16)
  have u88 : (¬ (w 21 = .G)) := fun z => h137 d u7 z x5
  exact h33 d u15 u88

private theorem h784 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 23 = .A)) → (¬ (w 23 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 3) (w 23))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h213 d x0 z x7
  have u7 : (¬ (w 1 = .C)) := fun z => h137 d z u88 x5
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d x1 x2 z u96)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d x4 x3 u7 z)
  exact h146 d u8 u95 x6

private theorem h785 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (¬ (w 3 = .U)) → (¬ (w 1 = .A)) → (Compatible (w 2) (w 20)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u104 : (¬ (w 25 = .G)) := fun z => h781 d z x3 x4 x5 x6 x7 x8 x9
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x3
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x3
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z x4
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x4
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x5
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x5
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x6
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x6
  have u6 : (¬ (w 1 = .U)) := fun z => h63 d x0 z u105
  have u102 : (¬ (w 25 = .U)) := fun z => h103 d x0 z u115
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d x0 z u114
  have u94 : (¬ (w 23 = .U)) := fun z => h95 d x0 z u113
  have u86 : (¬ (w 21 = .U)) := fun z => h91 d x0 z u112
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u103 : (¬ (w 25 = .C)) := fun z => h783 d z u13 u6 x1 x2 u123 u127 x9
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d u90 z u241
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u15 : (¬ (w 3 = .C)) := fun z => h784 d z u93 u94 u6 x2 u123 u125 x7
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 x1 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z x8
  have u8 : (¬ (w 1 = .G)) := fun z => h138 d z u87 u123
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d x2 u6 z u8)
  exact h149 d u7 u100 u126

private theorem h786 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (¬ (w 22 = .U)) → (¬ (w 1 = .U)) → (¬ (w 23 = .A)) → (¬ (w 1 = .A)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x0 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d x0 z x9
  have u95 : (¬ (w 23 = .C)) := fun z => h214 d x0 z x8
  have u8 : (¬ (w 1 = .G)) := fun z => h138 d z u87 x6
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d x4 x2 z u8)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 x5 u92)
  have u96 : (¬ (w 23 = .G)) := fun z => h145 d u7 z x7
  have u94 : (¬ (w 23 = .U)) := fun z => h607 d u89 z u241
  exact h24 d x3 u94 u95 u96

private theorem h787 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (¬ (w 3 = .G)) → (¬ (w 22 = .U)) → (¬ (w 24 = .A)) → (¬ (w 3 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u88 : (¬ (w 21 = .G)) := fun z => h137 d x0 z x6
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d x0 z x7
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z x4 u15 x1)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z x9
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x8
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d x3 u98 z u100)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 x2 x5 z)
  exact h614 d u92 u99 u242

private theorem h788 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → (Compatible (w 2) (w 20)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u104 : (¬ (w 25 = .G)) := fun z => h781 d z x2 x3 x4 x5 x6 x7 x8
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x2
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x2
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z x3
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x3
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x4
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x4
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x5
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x5
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x1 x0
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d z x0 x1 u104 u112 u113 u115 x6 x8
  have u1 : (¬ (w 0 = .A)) := fun z => h785 d z u14 u5 x2 x3 x4 x5 x6 x7 x8
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x0 x1)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d u2 z u115
  have u97 : (¬ (w 24 = .A)) := fun z => h100 d u2 z u114
  have u93 : (¬ (w 23 = .A)) := fun z => h96 d u2 z u113
  have u6 : (¬ (w 1 = .U)) := fun z => h108 d z u9 u116
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u16 : (¬ (w 3 = .G)) := fun z => h786 d z u90 u6 u93 u5 u91 u123 u125 x6 x8
  have u7 : (¬ (w 1 = .C)) := fun z => h787 d z u16 u90 u97 u14 u91 u123 u126 x7 x8
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h154 d u8 z u127
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z u103 u104)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 x8
  have u94 : (¬ (w 23 = .U)) := fun z => h607 d u89 z u241
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  exact h784 d u15 u93 u94 u6 u5 u123 u125 x6

private theorem h789 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 23 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u86 : (¬ (w 21 = .U)) := fun z => h135 d x0 z x5
  have u94 : (¬ (w 23 = .U)) := fun z => h143 d x0 z x6
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d x0 z x7
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x2 x1)
  have u93 : (¬ (w 23 = .A)) := fun z => h212 d u14 z x8
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d u14 z x9
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z x3)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u92 : (¬ (w 22 = .G)) := fun z => h610 d z u95 u241
  exact h23 d u89 u90 x4 u92

private theorem h790 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 23 = .G)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u5 : (¬ (w 1 = .A)) := fun z => h789 d z x0 x1 x3 x6 x7 x8 x10 x11 x13
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x2 x5)
  have u101 : (¬ (w 25 = .A)) := fun z => h152 d u6 z x10
  have u97 : (¬ (w 24 = .A)) := fun z => h148 d u6 z x9
  have u85 : (¬ (w 21 = .A)) := fun z => h136 d u6 z x7
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x1 x0)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z x13
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x12
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z x4)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 x6 z)
  exact h614 d u92 u99 u242

private theorem h791 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u101 : (¬ (w 25 = .A)) := fun z => h152 d x0 z x6
  have u97 : (¬ (w 24 = .A)) := fun z => h148 d x0 z x5
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x2 x3)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x4 x1)
  exact h611 d u89 u98 u242

private theorem h792 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (Compatible (w 3) (w 25))) → (¬ (w 23 = .G)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 1) (w 23))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h790 d z x0 x1 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x2)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d u16 z x2
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z x12
  have u95 : (¬ (w 23 = .C)) := fun z => h214 d u16 z x11
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u6 : (¬ (w 1 = .U)) := fun z => h791 d z u92 u99 x4 x6 x9 x10
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x1 x5)
  have u94 : (¬ (w 23 = .U)) := fun z => h143 d u5 z x8
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d u5 z x10
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 x3)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (¬ (w 22 = .U)) := fun z => h608 d z u93 u241
  exact h23 d u89 u90 x6 u92

private theorem h793 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 21))) → (¬ (Compatible (w 0) (w 21))) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z x4
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x4
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x5
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x0 z u105
  have u100 : (¬ (w 24 = .G)) := fun z => h101 d x0 z u114
  have u96 : (¬ (w 23 = .G)) := fun z => h97 d x0 z u113
  have u88 : (¬ (w 21 = .G)) := fun z => h93 d x0 z x3
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  exact h792 d u15 u7 x9 u96 u100 u8 x1 x2 u125 u126 x6 x7 x8

private theorem h794 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .G)) → (¬ (w 22 = .G)) → (¬ (w 1 = .G)) → (¬ (w 24 = .C)) → (¬ (w 1 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u6 : (¬ (w 1 = .U)) := fun z => h791 d z x1 x3 x0 x5 x6 x7
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x4 x2)
  have u98 : (¬ (w 24 = .U)) := fun z => h147 d u5 z x6
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d u5 z x7
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x3 x0)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (¬ (w 22 = .U)) := fun z => h612 d z u97 u242
  exact h23 d u89 u90 x5 x1

private theorem h795 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 2) (w 20)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z x1
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x1
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x2
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x2
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x3
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x3
  have u112 : (¬ (Compatible (w 0) (w 21))) := fun z => h639 d z x0
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z x0
  have u104 : (¬ (w 25 = .G)) := fun z => h781 d z x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u3 : (¬ (w 0 = .C)) := fun z => h793 d z u91 u123 u112 x1 x2 u127 x4 x5 x6
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h788 d u3 z x0 x1 x2 x3 x4 x5 x6)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u103 : (¬ (w 25 = .C)) := fun z => h106 d u4 z u115
  have u99 : (¬ (w 24 = .C)) := fun z => h102 d u4 z u114
  have u95 : (¬ (w 23 = .C)) := fun z => h98 d u4 z u113
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h794 d z u92 u8 u99 u7 u91 u126 u127)
  have u15 : (¬ (w 3 = .C)) := fun z => h217 d z u100 x5
  have u6 : (¬ (w 1 = .U)) := fun z => h776 d z u92 u99 u15 u3 x0 u126 u127 x5 x6
  have u5 : (¬ (w 1 = .A)) := fun z => h777 d z u92 u95 u15 u3 x0 u125 u127 x4 x6
  exact h2 d u5 u6 u7 u8

private theorem h796 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 0 = .G) → False := by
  intro x0 x1
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x1 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x0 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h157 d u11 x0 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h94 d x1 u87 z)
  exact h638 d u112 u128

private theorem h797 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 20 = .G)) → (¬ (w 20 = .C)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h207 d x0 z u141
  have u81 : (¬ (w 20 = .A)) := fun z => h575 d z u86 u233
  exact h21 d u81 u82 x2 x1

private theorem h798 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (Compatible (w 2) (w 20))) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h177 d u11 z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h796 d z x0
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x2 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d u14 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  exact h21 d u81 u82 x1 u84

private theorem h799 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u1 : (¬ (w 0 = .A)) := fun z => h63 d z x0 u105
  have u9 : (¬ (w 2 = .A)) := fun z => h108 d x0 z u116
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x2 x1)
  exact h28 d u2 u9

private theorem h800 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (¬ (w 25 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u4 : (¬ (w 0 = .G)) := fun z => h798 d z x2 x3 x6
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x10
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x0 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d x0 z x8
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x6
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z x1 x5)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 x2 z)
  have u87 : (¬ (w 21 = .C)) := fun z => h578 d u84 z u233
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x3 u16)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h155 d u9 u14 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h782 d u14 x4 u4 x5 z x7 x8 x9 u144)
  exact h638 d u112 u128

private theorem h801 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x7
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x7
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x8
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x8
  have u3 : (¬ (w 0 = .C)) := fun z => h101 d z x0 x4
  have u15 : (¬ (w 3 = .C)) := fun z => h217 d z x0 u143
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z x0 u236
  have u103 : (¬ (w 25 = .C)) := fun z => h626 d x0 z u245
  have u4 : (¬ (w 0 = .G)) := fun z => h798 d z u83 u15 x2
  have u2 : (¬ (w 0 = .U)) := fun z => h800 d z u103 u83 u15 u3 x1 x2 x3 x5 x6 x8
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u102 : (¬ (w 25 = .U)) := fun z => h103 d u1 z x5
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z x2
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h26 d z u102 u103 x1)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u82 : (¬ (w 20 = .U)) := fun z => h592 d z u101 u237
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u87 : (¬ (w 21 = .C)) := fun z => h578 d u84 z u233
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h780 d u101 u16 u4 u15 u3 z x5 u144)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  exact h156 d u10 u13 u128

private theorem h802 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 0 = .A) → False := by
  intro x0 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x1 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h156 d u10 x0 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h91 d x1 u86 z)
  exact h638 d u112 u128

private theorem h803 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 20 = .A)) → (¬ (w 24 = .U)) → (¬ (w 20 = .C)) → (¬ (w 24 = .G)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x5
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d x0 z u143
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 x2 z x4)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d x1 u82 x3 z)
  exact h590 d u84 u99 u236

private theorem h804 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 24 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x9
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x0 z)
  have u102 : (¬ (w 25 = .U)) := fun z => h103 d x0 z x7
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d x0 z x6
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z x5
  have u13 : (¬ (w 3 = .A)) := fun z => h802 d z x0
  have u14 : (¬ (w 3 = .U)) := fun z => h803 d z u81 u98 x1 x3 x8
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 x2 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d u16 z u144
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h26 d z u102 u103 x4)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x1 u84)
  exact h592 d u82 u101 u237

private theorem h805 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 0 = .A)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u4 : (¬ (w 0 = .G)) := fun z => h798 d z x2 x3 x5
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x9
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d x1 z x0 u4)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h800 d u2 z x2 x3 x0 x4 x5 x6 x7 x8 x9)
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x5
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z u103 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 x2
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x2 u84)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x3 u16)
  exact h208 d u14 u81 u141

private theorem h806 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 20 = .C)) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d x0 z u141
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d x0 z u144
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h803 d x0 u81 z x1 x2 x4)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 x1 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (¬ (w 22 = .A)) := fun z => h611 d z u98 u242
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d u84 z u237
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 x3 z)
  exact h62 d u92 u103

private theorem h807 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 0 = .C) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x1 z u105
  have u99 : (¬ (w 24 = .C)) := fun z => h590 d x0 z x6
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d x0 z x7
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h794 d x2 z u8 u99 u7 x3 x4 x5)
  exact h62 d u92 u103

private theorem h808 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 25 = .G)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x5
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x4
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x8
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x7
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h795 d z x3 x4 x5 x6 u143 u144
  have u100 : (¬ (w 24 = .G)) := fun z => h801 d z x2 u133 u113 u114 u115 x6 x7 x8
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x2
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x4
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x5
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x7
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x8
  have u1 : (¬ (w 0 = .A)) := fun z => h804 d z x0 x1 u100 x2 u133 u114 u115 x7 x8
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h805 d z u1 x0 x1 x2 u133 u113 u115 x6 x8)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u14 : (¬ (w 3 = .U)) := fun z => h806 d z x0 u100 u91 x7 x8
  have u84 : (¬ (w 20 = .G)) := fun z => h807 d z u3 u100 u91 u126 u127 u236 u237
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 x1 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d u16 z u144
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  exact h794 d u100 u92 u8 u99 u7 u91 u126 u127

private theorem h809 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 25 = .C)) → (¬ (w 0 = .C)) → (¬ (w 23 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z x1
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x4
  have u93 : (¬ (w 23 = .A)) := fun z => h212 d x0 z x7
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d x0 z x8
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z x1 x4)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u1 : (¬ (w 0 = .A)) := fun z => h103 d z u102 x6
  have u94 : (¬ (w 23 = .U)) := fun z => h607 d u89 z u241
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z x3)
  have u4 : (¬ (w 0 = .G)) := fun z => h98 d z u95 x5
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h782 d x0 x2 u4 x4 z x5 x6 x7 x8)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x2 u4)
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  exact h155 d u9 x0 u128

private theorem h810 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 25 = .C)) → (¬ (w 0 = .C)) → (¬ (w 23 = .G)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 24 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x6
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z x0
  have u14 : (¬ (w 3 = .U)) := fun z => h809 d z x0 x1 x2 x6 x7 x9 x10 x12
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x4 x3)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z x12
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x11
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h26 d z u102 x0 x6)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u2 : (¬ (w 0 = .U)) := fun z => h104 d z u101 x9
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 x1 z)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z x5)
  exact h102 d u4 u99 x8

private theorem h811 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d x0 z x6
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x0 z
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x3 x2)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x4 x1)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d u2 z x5
  exact h60 d u90 u101

private theorem h812 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x5
  have u13 : (¬ (w 3 = .A)) := fun z => h811 d z x0 x1 x2 u91 x7 x9
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x4 x3)
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d u14 z x9
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h782 d u14 x2 x1 x5 z x6 x7 x8 x9)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 x0)
  have u9 : (¬ (w 2 = .A)) := fun z => h155 d z u14 u128
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u1 : (¬ (w 0 = .A)) := fun z => h103 d z u102 x7
  exact h1 d u1 u2 x2 x1

private theorem h813 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 23 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 23 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u93 : (¬ (w 23 = .A)) := fun z => h212 d x0 z x8
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h782 d x0 x3 x2 x5 z x6 x7 x8 x9)
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z x1 x4)
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z u94 x6
  have u9 : (¬ (w 2 = .A)) := fun z => h155 d z x0 u128
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x3 x2)
  exact h28 d u2 u9

private theorem h814 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 23 = .G)) → (¬ (Compatible (w 3) (w 25))) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 24 = .G)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 0) (w 23))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h810 d z x0 x1 x3 x4 x5 x6 x7 x8 x9 x10 x11 x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h106 d z u103 x9
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h812 d z u4 x0 x3 x4 x6 x7 x9 x10 x2)
  have u95 : (¬ (w 23 = .C)) := fun z => h610 d u92 z u241
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d u92 z u242
  have u14 : (¬ (w 3 = .U)) := fun z => h813 d z u95 u4 x0 x1 x6 x7 x9 x10 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x4 x3)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z x11
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 x5)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x0 u4)
  exact h100 d u2 u97 x8

private theorem h815 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 25 = .G)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x5
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x4
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x3
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h795 d z x2 x3 x4 u142 u143 u144
  have u100 : (¬ (w 24 = .G)) := fun z => h801 d z x1 u133 u113 u114 u115 u142 x6 x7
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x5
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h808 d z x0 x1 x2 x3 x4 u142 x6 x7)
  have u12 : (¬ (w 2 = .G)) := fun z => h178 d z u83 u133
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z u83 u141
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z u235
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  exact h814 d u3 u96 u144 u16 x0 u100 x1 u113 u114 u115 u142 u143

private theorem h816 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h100 d x0 z x6
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x5
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x1 x4)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x2 x3)
  exact h587 d u81 u98 x7

private theorem h817 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u2 : (¬ (w 0 = .U)) := fun z => h816 d z x0 x3 x4 x5 x6 x7 x8
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x2 x1)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d u1 z x7
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z x6
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x0 x5)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x3 x4)
  exact h588 d u82 u97 x8

private theorem h818 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (¬ (w 22 = .G)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x0 z)
  have u102 : (¬ (w 25 = .U)) := fun z => h103 d x0 z x6
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z x5
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x2 x3)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x4 x1)
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z x7
  exact h60 d u90 u101

private theorem h819 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h817 d z x0 x1 x2 x3 x4 x6 x7 x9)
  have u92 : (¬ (w 22 = .G)) := fun z => h614 d z u99 u242
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z u92 x2 x3 x5 x6 x8 x10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x1 x0)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d u2 z x8
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x6
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x2 x3)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x5 u92)
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d u81 z x10
  exact h59 d u89 u102

private theorem h820 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x3
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x3
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x4
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d x0 z u105
  have u103 : (¬ (w 25 = .C)) := fun z => h106 d x0 z u115
  have u99 : (¬ (w 24 = .C)) := fun z => h102 d x0 z u114
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  exact h794 d x1 u92 u8 u99 u7 x2 u126 u127

private theorem h821 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 25 = .G)) → (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x5
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x4
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h795 d z x1 x2 x3 u142 u143 u144
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x1
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x2
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x6
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x0
  have u100 : (¬ (w 24 = .G)) := fun z => h801 d z x0 u133 u113 u114 u115 u142 x5 x6
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h815 d z x0 x1 x2 x3 x4 x5 x6)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d u15 z u141
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u4 : (¬ (w 0 = .G)) := fun z => h820 d z u100 u91 x2 x3
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h819 d u4 z u83 u84 u100 u91 u133 u114 u115 u236 u237)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h93 d u3 u88 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h158 d u12 u15 z)
  exact h638 d u112 u128

private theorem h822 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .G)) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h817 d x3 x2 x5 x4 x0 z x6 x7 x9)
  have u91 : (¬ (w 22 = .C)) := fun z => h613 d z u100 u242
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z x1 x4 x0 u91 x6 x8 x10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x5 x2)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d u2 z x8
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x6
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x4 x0)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 x1)
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d u81 z x10
  exact h59 d u89 u102

private theorem h823 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u13 : (¬ (w 3 = .A)) := fun z => h811 d z x2 x3 x5 x0 x6 x7
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x4 x1)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d u14 z x7
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x0 x2)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h103 d z u102 x6
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x5 x3)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h92 d u2 u85 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h155 d u9 u14 z)
  exact h638 d u112 u128

private theorem h824 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (¬ (Compatible (w 2) (w 3))) → (¬ (w 24 = .G)) → (¬ (w 3 = .G)) → (¬ (w 24 = .C)) → (¬ (w 3 = .C)) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h100 d x0 z x6
  have u14 : (¬ (w 3 = .U)) := fun z => h155 d u9 z x1
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x4 x2)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x5 x3)
  exact h215 d u13 u98 x7

private theorem h825 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 2) (w 22)) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x1
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x2
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h641 d z x0
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h795 d z x0 x1 x2 u142 u143 u144
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h821 d z x0 x1 x2 x3 x4 x5)
  have u3 : (¬ (w 0 = .C)) := fun z => h105 d z u104 u115
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z u104 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u103 : (¬ (w 25 = .C)) := fun z => h775 d z u104 x2
  have u4 : (¬ (w 0 = .G)) := fun z => h798 d z u83 u15 u133
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h822 d z u92 u4 u99 u83 u3 u133 u114 u115 u236 u237)
  have u87 : (¬ (w 21 = .C)) := fun z => h578 d u84 z u233
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h823 d z u16 u92 u4 u15 u3 u115 u144)
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d u91 z u242
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h779 d u91 u16 u4 u99 u95 u15 u3 z u113 u114 u142 u143)
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  have u2 : (¬ (w 0 = .U)) := fun z => h824 d z u128 u100 u16 u99 u15 u114 u143
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d u1 z u114
  have u13 : (¬ (w 3 = .A)) := fun z => h802 d z u1
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z u133
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  exact h803 d u14 u81 u98 u83 u100 x4

private theorem h826 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .C) → (w 1 = .G) → (¬ (w 0 = .G)) → (¬ (w 24 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z x0 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d x1 x0 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h817 d x4 x2 x6 x5 u84 x3 z x7 x8)
  exact h657 d u123 u133

private theorem h827 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (w 22 = .C) → (¬ (w 24 = .C)) → (¬ (w 23 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x1 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x10
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x10
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x0 x7
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x0 x7
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 x6 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 x1 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d z u8 x0 u100 x2 x4 x7 x8 u236
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h779 d x1 u16 x0 x2 x3 x5 x7 z u113 x8 x9 u143)
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h638 d u112 z
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h639 d u112 z
  have u2 : (¬ (w 0 = .U)) := fun z => h824 d z u128 u100 u16 x2 x5 x8 u143
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x7 x0)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d u1 z x8
  have u13 : (¬ (w 3 = .A)) := fun z => h802 d z u1
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z u133
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x5 u16)
  exact h803 d u14 u81 u98 x4 u100 x10

private theorem h828 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 23 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → (Compatible (w 2) (w 23)) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x8
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x8
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x11
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x0 z u242
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h827 d z x0 x2 x3 x4 x5 x6 x7 u114 x10 x11)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h796 d z u4
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 x4 x5 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u6 : (¬ (w 1 = .U)) := fun z => h776 d z x1 x2 x5 x7 u133 u126 x9 u143 x12
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x6 u8)
  have u98 : (¬ (w 24 = .U)) := fun z => h147 d u5 z u126
  have u86 : (¬ (w 21 = .U)) := fun z => h135 d u5 z u123
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x2 u100)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h216 d z u97 u143
  exact h4 d u13 u14 x5 u16

private theorem h829 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h796 d z x0
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x0 x4 x5 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u6 : (¬ (w 1 = .U)) := fun z => h776 d z x2 x3 x5 x7 u133 x8 x9 x10 x11
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x6 u8)
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d u5 z x9
  have u86 : (¬ (w 21 = .U)) := fun z => h135 d u5 z u123
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x1 x2)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x5 u16)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  exact h220 d u14 u101 x11

private theorem h830 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .G) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x1
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x1
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x2
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x2
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u3 : (¬ (w 0 = .C)) := fun z => h105 d z x0 u115
  have u7 : (¬ (w 1 = .C)) := fun z => h153 d z x0 u127
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z x0 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z x0 u237
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z x0 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z x0 u245
  have u103 : (¬ (w 25 = .C)) := fun z => h775 d z x0 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u91 : (¬ (w 22 = .C)) := fun z => h828 d z u92 u99 u95 u83 u15 u7 u3 x1 u127 x3 x4 u144
  have u4 : (¬ (w 0 = .G)) := fun z => h829 d z u91 u92 u99 u83 u15 u7 u3 u126 u127 u143 u144
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z u4 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z u4 u3
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h823 d u91 z u92 u4 u15 u3 u115 u144)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h822 d u84 u92 u4 u99 u83 u3 z u114 u115 u236 u237)
  exact h657 d u123 u133

private theorem h831 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .A) → (¬ (w 24 = .G)) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 0) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u2 : (¬ (w 0 = .U)) := fun z => h104 d z x0 x8
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z x0 u245
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x5 x4)
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x3 x1)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h612 d z u97 u242
  have u89 : (¬ (w 22 = .A)) := fun z => h180 d u10 z x7
  exact h23 d u89 u90 x6 x2

private theorem h832 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x1 x2
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x8
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x8
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x9
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x0 z u141
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d x0 z u144
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d x0 z u143
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h822 d u84 u92 x1 u99 u83 x2 z x6 x7 u236 u237)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u8 : (¬ (w 1 = .G)) := fun z => h138 d z u87 u123
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d u5 u6 z u8)
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d u7 z x5
  have u101 : (¬ (w 25 = .A)) := fun z => h831 d z u100 u92 u99 x1 x2 u91 x4 x7
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z u103 x3)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  exact h25 d u97 u98 u99 u100

private theorem h833 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (w 1 = .C) → (¬ (w 24 = .C)) → (¬ (w 3 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 20) (w 24))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x10
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d x6 x3 x0 x4 z x5 x8 u144)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d u15 z u141
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x1 u88 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h822 d u84 x0 x4 x2 u83 x5 z x7 x8 x9 u237)
  exact h657 d u123 u133

private theorem h834 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (¬ (w 24 = .C)) → (¬ (w 3 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 0) (w 24))) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x5
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x10
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x10
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x11
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x11
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d x0 z x6
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h833 d z x0 x1 x2 x3 x4 u91 x7 x8 u236 x11)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d x0 u92 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u96 : (¬ (w 23 = .G)) := fun z => h622 d z u103 u244
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h814 d x4 u96 u144 x2 z u100 x5 u113 x7 x8 x9 u143)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x0 u88 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h819 d x3 x4 u83 u84 u100 u91 z x7 x8 u236 u237)
  exact h657 d u123 u133

private theorem h835 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 0) (w 24))) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x7
  have u16 : (¬ (w 3 = .G)) := fun z => h832 d z x1 x2 x3 x4 x5 x6 u115 x9 x10
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x1 x2
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x3
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x7
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u7 : (¬ (w 1 = .C)) := fun z => h834 d z x0 u16 x1 x2 x3 x5 x6 u115 x8 x9 x10
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h154 d u8 z u127
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d u91 u16 u92 x1 z x2 u115 u144)
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d u15 z u143
  have u101 : (¬ (w 25 = .A)) := fun z => h831 d z u100 u92 x0 x1 x2 u91 x4 u115
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z u103 x3)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  exact h25 d u97 u98 x0 u100

private theorem h836 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 25 = .G)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 0) (w 24))) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z x2
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x6
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x8
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x9
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x0 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x0 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h832 d z x0 x1 x2 x3 x4 x5 u115 x8 x9
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h835 d z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9)
  have u8 : (¬ (w 1 = .G)) := fun z => h150 d z u99 x4
  have u84 : (¬ (w 20 = .G)) := fun z => h590 d z u99 u236
  have u92 : (¬ (w 22 = .G)) := fun z => h614 d z u99 u242
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d u5 u6 z u8)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d u91 u16 u92 x0 z x1 u115 u144)
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d u7 z x4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h819 d x0 x1 u83 u84 u100 u91 z x5 u115 u236 u237)
  exact h657 d u123 u133

private theorem h837 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (Compatible (w 2) (w 22))) → (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u104 : (¬ (w 25 = .G)) := fun z => h830 d z x2 x3 x4 x5 x6
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x2
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x2
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h836 d z x0 u104 x1 u126 u114 x3 x4 x5 x6)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u99 : (¬ (w 24 = .C)) := fun z => h102 d u4 z u114
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h820 d u4 z u91 x2 x3)
  have u92 : (¬ (w 22 = .G)) := fun z => h181 d u11 z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h217 d z u100 u143
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z u100 u236
  exact h829 d u4 u91 u92 u99 u83 u15 u7 x0 u126 u127 u143 u144

private theorem h838 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u14 : (¬ (w 3 = .U)) := fun z => h806 d z x0 x4 x5 x6 x7
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z x3 x0
  exact h4 d u13 u14 x1 x2

private theorem h839 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (Compatible (w 1) (w 21))) → (¬ (w 24 = .C)) → (¬ (w 1 = .C)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d x0 z x7
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 x1
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x2 x4)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x3 x5)
  exact h147 d u5 u98 x6

private theorem h840 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (w 2 = .G) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 24))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z x6 u116
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x9
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h838 d z x0 x1 x3 x4 x7 x9 x10)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d x6 u83 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u14 : (¬ (w 3 = .U)) := fun z => h839 d z u123 x2 u7 x4 x5 x8 u143
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x0 x1)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z u143
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z u86 u123
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x2 x4)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 x5)
  exact h148 d u6 u97 x8

private theorem h841 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 0 = .C) → False := by
  intro x0 x1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x1 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h158 d u12 x0 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h93 d x1 u88 z)
  exact h638 d u112 u128

private theorem h842 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (Compatible (w 1) (w 21))) → (¬ (w 22 = .G)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d x0 z x7
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z u86 x1
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x3 x4)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x5 x2)
  have u101 : (¬ (w 25 = .A)) := fun z => h152 d u6 z x6
  exact h60 d u90 u101

private theorem h843 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 20 = .G)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (w 2 = .G) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 24))) → (¬ (Compatible (w 1) (w 25))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z x5 u116
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h840 d x1 x0 z x2 x3 x4 x5 x6 x7 x9 x10)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h838 d z x1 x0 x2 x3 x6 x9 x10)
  have u92 : (¬ (w 22 = .G)) := fun z => h614 d z u99 u242
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d x5 u83 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u13 : (¬ (w 3 = .A)) := fun z => h842 d z u123 u92 u7 x4 x6 x8 u144
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x1 x0)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d u14 z u144
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 u123
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 x4)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x6 u92)
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d u5 z x8
  exact h59 d u89 u102

private theorem h844 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 2) (w 23)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x1
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x2
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x3
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x3
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h647 d z x0
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z x0
  have u134 : (¬ (Compatible (w 2) (w 22))) := fun z => h825 d z x0 x1 x2 x3 x4
  have u104 : (¬ (w 25 = .G)) := fun z => h830 d z x0 x1 u142 x3 x4
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h837 d z u134 x0 x1 u142 x3 x4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u100 : (¬ (w 24 = .G)) := fun z => h101 d u3 z u114
  have u84 : (¬ (w 20 = .G)) := fun z => h807 d z u3 u100 u91 u126 u127 u236 u237
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z u3
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h843 d z u15 u84 u100 u8 u12 u91 u126 u127 x3 x4)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d u16 z u144
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  exact h794 d u100 u92 u8 u99 u7 u91 u126 u127

private theorem h845 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .A) → (¬ (Compatible (w 1) (w 22))) → (¬ (w 22 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 1) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u102 : (¬ (w 25 = .U)) := fun z => h151 d x0 z x4
  have u90 : (¬ (w 22 = .U)) := fun z => h139 d x0 z x1
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  exact h23 d u89 u90 x3 x2

private theorem h846 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 1) (w 22))) → (¬ (w 22 = .G)) → (¬ (w 22 = .C)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 1) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u5 : (¬ (w 1 = .A)) := fun z => h845 d z x0 x1 x2 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x3 x4)
  have u101 : (¬ (w 25 = .A)) := fun z => h152 d u6 z x5
  have u89 : (¬ (w 22 = .A)) := fun z => h140 d u6 z x0
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  exact h23 d u89 u90 x2 x1

private theorem h847 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (¬ (w 23 = .G)) → (¬ (w 23 = .C)) → False := by
  intro x0 x1 x2
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x0 z)
  have u94 : (¬ (w 23 = .U)) := fun z => h607 d x0 z u241
  have u93 : (¬ (w 23 = .A)) := fun z => h619 d z u102 u244
  exact h24 d u93 u94 x2 x1

private theorem h848 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (¬ (w 22 = .C)) → (¬ (w 23 = .C)) → (w 0 = .C) → (¬ (Compatible (w 1) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x3 z u105
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h846 d z x0 x1 u7 u8 x4)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u96 : (¬ (w 23 = .G)) := fun z => h97 d x3 z u113
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 x2
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x1 x0)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d u90 z u241
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  exact h24 d u93 u94 x2 u96

private theorem h849 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .G)) → (¬ (w 3 = .C)) → (Compatible (w 21) (w 24)) → (¬ (w 24 = .G)) → (¬ (w 1 = .G)) → (w 2 = .G) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (¬ (Compatible (w 1) (w 25))) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h843 d x7 x1 x0 x3 x4 x5 x6 z x8 x9 x2)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h838 d z x1 x7 x0 x3 x6 x9 x2)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x9
  exact h178 d x5 u83 u133

private theorem h850 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (Compatible (w 2) (w 23))) → (¬ (Compatible (w 1) (w 25))) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x0 z u105
  have u104 : (¬ (w 25 = .G)) := fun z => h105 d x0 z x3
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z x0
  have u95 : (¬ (w 23 = .C)) := fun z => h186 d u12 z x1
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h848 d z u91 u95 x0 x2)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z u103 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  exact h849 d u84 u15 x5 u100 u8 u12 u91 u16 x2 x4

private theorem h852 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2 x3
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x0 x3
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x0 x3
  exact h2 d u5 u6 x2 x1

private theorem h853 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 23 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 23))) → (¬ (Compatible (w 0) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h106 d x0 z x4
  have u96 : (¬ (w 23 = .G)) := fun z => h185 d u11 z x3
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 x1
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x2 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d u90 z u241
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  exact h24 d u93 u94 x1 u96

private theorem h854 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 22 = .G)) → (w 1 = .G) → (¬ (w 0 = .G)) → (¬ (w 23 = .C)) → (¬ (w 22 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x8
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x8
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x9
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x9
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d x0 z u241
  have u2 : (¬ (w 0 = .U)) := fun z => h104 d z u101 x7
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 x6 x3)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h24 d u93 u94 x4 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h213 d z u96 u142
  have u83 : (¬ (w 20 = .C)) := fun z => h585 d z u96 u235
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h823 d x5 z x1 x3 u15 x6 x7 u144)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d x2 u87 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h818 d u1 x1 u83 u84 x5 z x7 u237)
  exact h657 d u123 u133

private theorem h856 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .C)) → (¬ (w 22 = .G)) → (w 1 = .G) → (¬ (w 22 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d x2 z u116
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x6
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x6
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x7
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u90 : (¬ (w 22 = .U)) := fun z => h854 d z x1 x2 u4 x0 x3 x4 x5 x6 x7
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x3 x1)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h847 d u89 z x0)
  have u1 : (¬ (w 0 = .A)) := fun z => h103 d z u102 x5
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u15 : (¬ (w 3 = .C)) := fun z => h213 d z u96 u142
  have u83 : (¬ (w 20 = .C)) := fun z => h585 d z u96 u235
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x4 u4)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h823 d x3 z x1 u4 u15 x4 x5 u144)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d x2 u87 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  exact h175 d u9 u82 u133

private theorem h857 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (¬ (w 22 = .C)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x2
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x2
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x2 x3 x4 x5
  have u3 : (¬ (w 0 = .C)) := fun z => h850 d z u135 u127 u115 x4 x5
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x3
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d x0 z u116
  have u103 : (¬ (w 25 = .C)) := fun z => h154 d x0 z u127
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h856 d z u92 x0 x1 u3 u115 x3 x5)
  have u125 : (Compatible (w 1) (w 23)) := Classical.byContradiction (fun z => h146 d x0 u95 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h214 d z u95 u142
  have u84 : (¬ (w 20 = .G)) := fun z => h586 d z u95 u235
  have u100 : (¬ (w 24 = .G)) := fun z => h617 d u95 z u243
  have u104 : (¬ (w 25 = .G)) := fun z => h621 d u95 z u244
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h645 d z u125
  have u134 : (¬ (Compatible (w 2) (w 22))) := fun z => h658 d u125 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d x1 u16 u92 u4 z u3 u115 u144)
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h836 d u4 u3 u104 u134 z u114 x2 u142 x4 x5)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  exact h819 d u4 u3 u83 u84 u100 x1 u133 u114 u115 u236 u237

private theorem h858 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (¬ (w 25 = .C)) → (¬ (w 22 = .G)) → (¬ (w 25 = .G)) → (w 1 = .C) → (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x9
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x9
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x10
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u16 : (¬ (w 3 = .G)) := fun z => h214 d z x0 u142
  have u84 : (¬ (w 20 = .G)) := fun z => h586 d z x0 u235
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d x6 u16 x2 x5 z x7 x8 u144)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x4 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z x2 u83 u84 x6 u133 x8 u237
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x7 x5)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h104 d u2 z x8
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z u133
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d u101 z x1 x3)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  exact h591 d u81 u102 u237

private theorem h859 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 23 = .C)) → (¬ (w 22 = .G)) → (w 1 = .C) → (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 3) (w 23))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x0 z u141
  have u96 : (¬ (w 23 = .G)) := fun z => h213 d x0 z x8
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x3 u88 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 x1
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x5 x2)
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z x2 u83 u84 x5 u133 x7 x9
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x6 x4)
  exact h104 d u2 u101 x7

private theorem h860 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 0) (w 20))) → (¬ (w 20 = .G)) → (¬ (w 20 = .C)) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 25))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z x4 x3 x2 x6 x0 x8 x9
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x7 x5)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h88 d u2 z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z x0
  exact h21 d u81 u82 x3 x2

private theorem h861 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 25 = .A)) → (¬ (w 24 = .G)) → (¬ (w 24 = .C)) → (¬ (w 25 = .C)) → (¬ (w 22 = .G)) → (¬ (w 25 = .G)) → (¬ (w 22 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z x0
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h26 d x0 z x3 x5)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x6 x4)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  exact h25 d u97 u98 x2 x1

private theorem h862 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 25 = .C)) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x4
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x4
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x4 x5 x6 x7
  have u3 : (¬ (w 0 = .C)) := fun z => h850 d z u135 u127 u115 x6 x7
  have u8 : (¬ (w 1 = .G)) := fun z => h857 d z x3 x4 x5 x6 x7
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d x2 u8 z u3)
  have u104 : (¬ (w 25 = .G)) := fun z => h153 d u7 z u127
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z x2 u3
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z x2 u3
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x5
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x7
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u95 : (¬ (w 23 = .C)) := fun z => h858 d z x0 x1 u104 u7 x2 x3 u3 u115 x5 x7
  have u15 : (¬ (w 3 = .C)) := fun z => h859 d z u95 x1 u7 x2 x3 u3 u115 u142 u237
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h823 d x3 z x1 x2 u15 u3 u115 u144)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d u16 z u141
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d u7 u16 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h860 d z u111 u84 u83 x1 x2 x3 u3 u115 u237)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x6
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d u7 z u126
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h861 d z u100 u99 x0 x1 u104 x3)
  have u2 : (¬ (w 0 = .U)) := fun z => h104 d z u101 u115
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h831 d u101 u100 x1 u99 x2 u3 x3 z u115)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 x2)
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h658 d z u134
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h612 d z u97 u242
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h786 d u16 u90 u6 z u5 x3 u123 u125 u142 u144)
  exact h184 d u10 u93 u135

private theorem h863 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x3
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x3
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x3 x4 x5 x6
  have u3 : (¬ (w 0 = .C)) := fun z => h850 d z u135 u127 u115 x5 x6
  have u8 : (¬ (w 1 = .G)) := fun z => h857 d z x2 x3 x4 x5 x6
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d x1 u8 z u3)
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x6
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h862 d z x0 x1 x2 x3 x4 x5 x6)
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z u103 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h823 d x2 u16 x0 x1 z u3 u115 u144)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h818 d z x0 u83 u84 x2 u133 u115 u237
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h819 d x1 u3 u83 u84 u100 x2 u133 z u115 u236 u237)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 x1)
  have u134 : (¬ (Compatible (w 2) (w 22))) := fun z => h646 d u114 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h179 d u9 z u134
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z u133
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x2 x0)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  exact h591 d u81 u102 u237

private theorem h864 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 22 = .C)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u8 : (¬ (w 1 = .G)) := fun z => h857 d z x1 x2 x3 x4 x5
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x2
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x2
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x2 x3 x4 x5
  have u3 : (¬ (w 0 = .C)) := fun z => h850 d z u135 u127 u115 x4 x5
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x3
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d x0 u8 z u3)
  have u104 : (¬ (w 25 = .G)) := fun z => h153 d u7 z u127
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h863 d z x0 x1 x2 x3 x4 x5)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 u92 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d u92 z u242
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z u103 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u96 : (¬ (w 23 = .G)) := fun z => h622 d z u103 u244
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h834 d u7 u99 u16 x0 u3 u104 z u114 u115 u142 x4 x5)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h814 d u3 u96 u144 u16 z u100 u104 u113 u114 u115 u142 u143)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h819 d x0 u3 z u84 u100 x1 u133 u114 u115 u236 u237)
  exact h577 d u83 u88 u233

private theorem h865 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x1 x2 x3 x4
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x1
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h857 d z x0 x1 x2 x3 x4
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h864 d z x0 x1 x2 x3 x4)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u103 : (¬ (w 25 = .C)) := fun z => h106 d u4 z u115
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h853 d u4 z x0 u135 u115)
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d u4 u95 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h846 d z u92 x0 u7 u8 u127)
  exact h640 d u113 u124

private theorem h866 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 24 = .G)) → (¬ (w 0 = .C)) → (¬ (Compatible (w 1) (w 25))) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h796 d z x0
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x0 x3 x4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x9
  have u6 : (¬ (w 1 = .U)) := fun z => h776 d z x1 x2 x4 x7 u133 u126 x8 u143 x10
  have u14 : (¬ (w 3 = .U)) := fun z => h839 d z u123 x2 x5 x6 u8 u126 u143
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x5 u8)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x4 u16)
  have u86 : (¬ (w 21 = .U)) := fun z => h135 d u5 z u123
  exact h31 d u13 u86

private theorem h867 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (w 22 = .C) → (Compatible (w 21) (w 23)) → (¬ (w 23 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → (¬ (w 24 = .C)) → (¬ (Compatible (w 3) (w 23))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h827 d x0 x1 x8 x3 x4 x5 x6 x7 z x9 x2)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d x0 z x6 x7)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  exact h142 d u8 x1 u124

private theorem h868 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 2) (w 24)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h653 d z x0
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z x0
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h844 d z x0 x1 x2 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h850 d z u135 u127 u115 x2 x3
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h865 d z x0 x1 x2 x3)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d u91 z u242
  have u7 : (¬ (w 1 = .C)) := fun z => h153 d z u104 u127
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z u104 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u103 : (¬ (w 25 = .C)) := fun z => h775 d z u104 x0
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u4 : (¬ (w 0 = .G)) := fun z => h866 d z u92 u99 u83 u15 u7 u100 u3 u127 x2 u144
  exact h867 d u4 u91 x2 u95 u83 u15 u7 u3 u99 u142

private theorem h869 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 22 = .C) → False := by
  intro x0 x1
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x1 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h105 d x0 u104 z)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h182 d u12 x1 z)
  exact h651 d u115 u134

private theorem h870 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (w 22 = .C) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x3
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x3 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x3 z u242
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x5
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h867 d z x3 x5 u95 x1 x2 x0 u3 u99 x4)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h796 d z u4
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 x1 x2 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x5
  have u14 : (¬ (w 3 = .U)) := fun z => h839 d z u123 u99 x0 u100 u8 u126 u143
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x2 u16)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z u143
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z u86 u123
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x0 u8)
  exact h148 d u6 u97 u126

private theorem h871 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 3 = .G)) → (w 1 = .C) → (¬ (w 0 = .C)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 24 = .G)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u4 : (¬ (w 0 = .G)) := fun z => h66 d z x2 u105
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x8
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d x0 z x5)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x0 z
  have u122 : (Compatible (w 1) (w 20)) := Classical.byContradiction (fun z => h133 d x2 u84 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x3 u4)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h643 d z u122 x8
  have u128 : (¬ (Compatible (w 2) (w 3))) := fun z => h655 d u122 z
  exact h824 d u2 u128 x7 x1 x4 x6 u114 u143

private theorem h872 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 1 = .C) → (¬ (w 0 = .C)) → (¬ (w 20 = .C)) → (¬ (w 24 = .G)) → (¬ (Compatible (w 2) (w 24))) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u4 : (¬ (w 0 = .G)) := fun z => h66 d z x1 u105
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d x0 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h803 d x0 u81 z x3 x4 x6)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 x3 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h187 d z u98 x5
  have u122 : (Compatible (w 1) (w 20)) := Classical.byContradiction (fun z => h133 d x1 u84 z)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h643 d z u122 x6
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u1 : (¬ (w 0 = .A)) := fun z => h99 d z u98 u114
  exact h1 d u1 u2 x2 u4

private theorem h873 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .G)) → (¬ (w 3 = .U)) → (w 1 = .C) → (¬ (w 0 = .C)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (w 24 = .G)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u13 : (¬ (w 3 = .A)) := fun z => h871 d z x0 x2 x3 x4 x5 x6 x7 x8
  exact h4 d u13 x1 x6 x0

private theorem h874 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (¬ (Compatible (w 0) (w 24))) → (w 22 = .C) → (¬ (Compatible (w 2) (w 24))) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x2 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x2 z u242
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x0 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d x0 z x1
  have u97 : (¬ (w 24 = .A)) := fun z => h188 d u10 z x3
  exact h25 d u97 u98 u99 u100

private theorem h875 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 0) (w 24))) → (¬ (w 0 = .G)) → (w 22 = .C) → (¬ (Compatible (w 2) (w 24))) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x2
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x2 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x2 z u242
  have u1 : (¬ (w 0 = .A)) := fun z => h874 d z x0 x2 x3
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 x1)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h100 d u2 z x0
  have u98 : (¬ (w 24 = .U)) := fun z => h187 d u9 z x3
  exact h25 d u97 u98 u99 u100

private theorem h876 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .U) → (¬ (Compatible (w 0) (w 20))) → (¬ (w 20 = .G)) → (¬ (Compatible (w 2) (w 23))) → (¬ (w 23 = .C)) → (¬ (w 20 = .C)) → (¬ (w 23 = .G)) → (¬ (Compatible (w 20) (w 23))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h88 d x0 z x1
  have u94 : (¬ (w 23 = .U)) := fun z => h183 d u9 z x3
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x5 x2)
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 x4 x6)
  exact h584 d u82 u93 x7

private theorem h877 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x1 x2 x3
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x1
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h609 d x0 z u241
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x0 z u242
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z u104 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x0
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h870 d z u83 u15 x0 u142 x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h66 d z u7 u105
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d u7 u104 z)
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u14 : (¬ (w 3 = .U)) := fun z => h872 d z u7 u3 u83 u100 u136 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h873 d z u14 u7 u3 u99 u83 u15 u100 x2)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d u7 u16 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u2 : (¬ (w 0 = .U)) := fun z => h876 d z u111 u84 u135 u95 u83 u96 u235
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h87 d u1 z u111
  have u93 : (¬ (w 23 = .A)) := fun z => h184 d u10 z u135
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  exact h583 d u81 u94 u235

private theorem h878 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (w 24 = .G) → (¬ (w 0 = .G)) → (w 21 = .C) → (w 20 = .A) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x5 x0 x2)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h176 d u10 x4 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x6
  have u8 : (¬ (w 1 = .G)) := fun z => h138 d z x3 u123
  have u7 : (¬ (w 1 = .C)) := fun z => h149 d z x1 u126
  exact h852 d x2 u8 u7 x0

private theorem h882 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (Compatible (w 0) (w 25)) → (¬ (w 0 = .C)) → (¬ (w 23 = .C)) → (¬ (w 0 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h652 d x1 z
  have u134 : (¬ (Compatible (w 2) (w 22))) := fun z => h651 d x1 z
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h847 d x0 z x3)
  have u10 : (¬ (w 2 = .U)) := fun z => h180 d z x0 u134
  have u11 : (¬ (w 2 = .C)) := fun z => h185 d z u96 u135
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  exact h1 d u1 x4 x2 u4

private theorem h883 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 0) (w 25)) → (¬ (w 0 = .C)) → (¬ (w 22 = .G)) → (¬ (w 3 = .G)) → (¬ (w 23 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h652 d x0 z
  have u89 : (¬ (w 22 = .A)) := fun z => h882 d z x0 x1 x4 x6
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x7 x2)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d u90 z u241
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 x8
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x5 x3)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h24 d u93 u94 x4 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u11 : (¬ (w 2 = .C)) := fun z => h185 d z u96 u135
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 x6 x1 z)
  exact h30 d u4 u11

private theorem h884 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 22 = .G)) → (¬ (w 3 = .G)) → (¬ (w 24 = .C)) → (¬ (w 23 = .C)) → (¬ (w 3 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 24))) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x10
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h883 d z x0 x1 x2 x4 x5 x6 x7 u144
  have u8 : (¬ (w 1 = .G)) := fun z => h856 d x4 x1 z x7 x0 u115 x9 x10
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h823 d x7 x2 x1 z x5 x0 u115 u144)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h853 d u4 x4 x7 z u115)
  have u100 : (¬ (w 24 = .G)) := fun z => h189 d u11 z x8
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z u135
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  exact h794 d u100 x1 u8 x3 u7 x7 u126 u127

private theorem h887 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 22))) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h139 d z x0 x2
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 x7
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x3 x4)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x6 x5)
  exact h112 d u6 u13 x1

private theorem h889 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 22 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x6 x7 x8
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x6 x7 x8
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x7
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d x0 z u141
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h806 d x0 x4 z u91 x7 x8)
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u95 : (¬ (w 23 = .C)) := fun z => h617 d z u100 u243
  have u103 : (¬ (w 25 = .C)) := fun z => h626 d u100 z u245
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 x4 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u99 : (¬ (w 24 = .C)) := fun z => h590 d u84 z u236
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h884 d z u92 x3 u99 u95 x2 x5 u91 u136 x6 x8)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 u91 u92)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 u84 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x0 u117
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  exact h2 d u5 u6 u7 u8

private theorem h890 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x5 x6 x7
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x7
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u14 : (¬ (w 3 = .U)) := fun z => h889 d z x0 x1 x2 x3 x4 x5 x6 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x1 x2)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z u144
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z x3)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d u84 z u237
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 x0 u91 z)
  exact h62 d u92 u103

private theorem h891 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x4 x5 x6
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x4 x5 x6
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x4
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x6
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h890 d z x0 x1 x2 x3 x4 x5 x6)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x0 x1)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z x2)
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d u84 z u235
  have u99 : (¬ (w 24 = .C)) := fun z => h590 d u84 z u236
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d u84 z u237
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h884 d z u92 x1 u99 u95 x0 x3 u91 u136 x4 x6)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 u84 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  exact h887 d u90 u117 u124 u7 u8 x1 x0 u144

private theorem h892 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → (w 20 = .A) → (w 24 = .C) → (w 23 = .C) → (w 22 = .U) → (¬ (w 0 = .C)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h852 d z x0 x1 x6)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d u4 x4 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d u4 x3 z)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x7
  have u5 : (¬ (w 1 = .A)) := fun z => h139 d z x5 u124
  have u6 : (¬ (w 1 = .U)) := fun z => h132 d z x2 u122
  exact h2 d u5 u6 x1 x0

private theorem h893 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 24 = .C) → (w 23 = .C) → (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x3 z
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x3 z u143
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x3 z u141
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d x0 z u116
  have u125 : (Compatible (w 1) (w 23)) := Classical.byContradiction (fun z => h146 d x0 x2 z)
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h150 d x0 x1 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h645 d z u125
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h649 d z u125
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x6
  exact h819 d u4 u3 x4 u84 u100 x5 u133 u114 u115 u236 x7

private theorem h894 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 23 = .G)) → (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x2 z
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x2 z u143
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x2 z u141
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x2 z)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d x0 z u241
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d x0 z u242
  have u82 : (¬ (w 20 = .U)) := fun z => h592 d z u101 x7
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z x1)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x3 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h893 d z u99 u95 x2 x3 x5 x6 x7
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h892 d u8 z u81 u99 u95 x0 u3 x6)
  have u4 : (¬ (w 0 = .G)) := fun z => h66 d z u7 u105
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x4 u3 u4)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  exact h176 d u10 u81 u133

private theorem h895 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (¬ (Compatible (w 2) (w 20))) → (w 0 = .A) → (¬ (w 22 = .U)) → (¬ (w 20 = .G)) → (¬ (w 20 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x2 z)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x3 x6 x0)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h818 d x2 x0 x5 x4 x6 x1 z x7)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h180 d u10 u89 z)
  exact h651 d u115 u134

private theorem h896 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (¬ (w 22 = .U)) → (¬ (w 0 = .C)) → (¬ (w 24 = .G)) → (¬ (w 20 = .G)) → (w 21 = .G) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u4 : (¬ (w 0 = .G)) := fun z => h66 d z x0 u105
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x0 x5 z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x7 x2 u4)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h895 d z u133 u1 x1 x4 x6 x8 x10)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d x0 u92 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d u92 z u242
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  exact h817 d u99 u4 x2 x6 x4 x3 u133 u114 x9

private theorem h897 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (¬ (w 1 = .C)) → (¬ (w 24 = .G)) → (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (¬ (Compatible (w 2) (w 24))) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x4 z
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x4 z u141
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x6 u3 x0)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d x0 z x2 u3)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d u8 x4 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h188 d u10 z x7
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x1 x3)
  have u82 : (¬ (w 20 = .U)) := fun z => h87 d u1 z u111
  have u81 : (¬ (w 20 = .A)) := fun z => h587 d z u98 x8
  exact h21 d u81 u82 x5 u84

private theorem h899 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 0 = .G) → False := by
  intro x0 x1
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x1 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x0 z)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h181 d u11 x0 z)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h106 d x1 u103 z)
  exact h651 d u115 u134

private theorem h900 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .C)) → (¬ (w 1 = .C)) → (¬ (w 22 = .U)) → (¬ (w 24 = .G)) → (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 24))) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h897 d z x0 x1 x3 x4 x5 x6 x8 x9)
  have u92 : (¬ (w 22 = .G)) := fun z => h899 d z u4
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x2 x7 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  exact h25 d u97 u98 x0 x3

private theorem h901 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 24))) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x6
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x0 z u141
  have u96 : (¬ (w 23 = .G)) := fun z => h213 d x0 z x5
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x0 z u143
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x0 z
  have u90 : (¬ (w 22 = .U)) := fun z => h894 d z u96 x0 x1 x2 x3 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h896 d z u90 u3 u100 u84 u88 x1 x2 x3 u236 x7
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h900 d z u7 u90 u100 x0 x1 x2 x3 x4 u236)
  have u92 : (¬ (w 22 = .G)) := fun z => h614 d z u99 u242
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x3 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h847 d u89 u96 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 x7
  have u8 : (¬ (w 1 = .G)) := fun z => h893 d z u99 u95 x0 x1 x3 x6 x7
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x1 u84)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h852 d z u8 u7 u3)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d u4 u99 z)
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x6
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u5 : (¬ (w 1 = .A)) := fun z => h131 d z u82 u122
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  exact h2 d u5 u6 u7 u8

private theorem h902 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (w 22 = .A) → (¬ (w 0 = .G)) → (¬ (w 23 = .C)) → (¬ (w 0 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x1 z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x4 x0 x2)
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h882 d x1 z x0 x3 x4
  exact h103 d u1 u102 u115

private theorem h903 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (¬ (w 20 = .G)) → (¬ (w 0 = .G)) → (¬ (w 23 = .C)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x0 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d x0 z u242
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 x8
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x5 x1)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 x4 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h902 d z x0 x2 x3 x6)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x7
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u5 : (¬ (w 1 = .A)) := fun z => h131 d z u82 u122
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z x0 u124
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d u5 u6 z u8)
  exact h109 d u7 u12 u116

private theorem h904 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x2 x3 x4
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x2 x3 x4
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x3
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u15 : (¬ (w 3 = .C)) := fun z => h901 d z x0 x1 u91 u136 u142 x3 u237
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h891 d u15 z x0 x1 x2 x3 x4)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d u16 z u144
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u95 : (¬ (w 23 = .C)) := fun z => h214 d u16 z u142
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d u16 z
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u89 : (¬ (w 22 = .A)) := fun z => h903 d z u84 u4 u95 u99 x0 x1 x3 u237
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u82 : (¬ (w 20 = .U)) := fun z => h592 d z u101 u237
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 x0 u84)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h878 d z u100 u4 u87 u81 x1 x3)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x3
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u6 : (¬ (w 1 = .U)) := fun z => h132 d z u81 u122
  have u5 : (¬ (w 1 = .A)) := fun z => h139 d z u90 u124
  exact h2 d u5 u6 u7 u8

private theorem h905 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 24 = .G)) → (w 20 = .C) → (¬ (w 0 = .U)) → (¬ (Compatible (w 2) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d x2 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z x2 u141
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d x0 z u242
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 x5
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z x1)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u12 : (¬ (w 2 = .G)) := fun z => h190 d z u99 x4
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 x3 u3 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d u4 u99 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d u4 x2 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  exact h887 d x0 u117 u124 u7 u8 u16 u15 x5

private theorem h906 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 22 = .U)) → (¬ (w 23 = .G)) → (w 20 = .C) → (¬ (w 22 = .C)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d x3 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z x3 u141
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d x0 z u105
  have u92 : (¬ (w 22 = .G)) := fun z => h899 d z x0
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d x0 x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 x4 u92)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h847 d u89 x2 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 x5
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d x0 u95 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z u14 u117
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  exact h2 d u5 u6 u7 u8

private theorem h907 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (¬ (w 22 = .U)) → (¬ (w 23 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 20) (w 23))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d x0 z x4
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d x0 z x5
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z x2 u95
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  exact h23 d u89 x1 x3 u92

private theorem h908 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x3
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x3 x4 x5
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h904 d z x2 x3 x4 x5)
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z u235
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x3 x4 x5
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u100 : (¬ (w 24 = .G)) := fun z => h589 d u83 z u236
  have u90 : (¬ (w 22 = .U)) := fun z => h905 d z u100 u83 x2 u136 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h907 d z u90 u96 u91 u235 u237
  have u4 : (¬ (w 0 = .G)) := fun z => h906 d z u90 u96 u83 u91 u144
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d u83 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z u83 u141
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h852 d u4 x0 x1 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h190 d u12 z u136
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 u83 z)
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h840 d u15 u16 u99 u84 u100 x0 u12 u91 z x4 x5)
  exact h659 d u126 u133 x4

private theorem h909 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (¬ (w 0 = .G)) → (w 20 = .C) → (¬ (w 0 = .U)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 2) (w 24))) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d x2 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x6
  have u100 : (¬ (w 24 = .G)) := fun z => h589 d x2 z u236
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z x2 u141
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z x0 u105
  have u122 : (Compatible (w 1) (w 20)) := Classical.byContradiction (fun z => h134 d x0 x2 z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x3 u3 x1)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h643 d z u122 x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h99 d u1 z u114
  have u97 : (¬ (w 24 = .A)) := fun z => h188 d u10 z x5
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u92 : (¬ (w 22 = .G)) := fun z => h614 d z u99 u242
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h150 d x0 u99 z)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h823 d x4 u16 u92 x1 u15 u3 z x7)
  exact h650 d u115 u126

private theorem h910 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (w 2 = .U) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → (¬ (w 22 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x4 x7 x0)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h823 d x7 x6 x0 x3 x5 x2 z x8)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h180 d x1 u89 z)
  exact h651 d u115 u134

private theorem h911 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .U)) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x1 x2 x3
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x1 x2 x3
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h762 d z x1
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x1
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h904 d z x0 x1 x2 x3)
  have u16 : (¬ (w 3 = .G)) := fun z => h210 d z u83 u141
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d u83 z u233
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z u235
  have u100 : (¬ (w 24 = .G)) := fun z => h589 d u83 z u236
  have u104 : (¬ (w 25 = .G)) := fun z => h593 d u83 z u237
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u90 : (¬ (w 22 = .U)) := fun z => h905 d z u100 u83 x0 u136 u144
  have u4 : (¬ (w 0 = .G)) := fun z => h906 d z u90 u96 u83 u91 u144
  have u8 : (¬ (w 1 = .G)) := fun z => h909 d z u4 u83 x0 u91 u136 x2 u144
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h908 d u8 z x0 x1 x2 x3)
  have u12 : (¬ (w 2 = .G)) := fun z => h109 d u7 z u116
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z x0 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h910 d z u10 u3 u4 u90 u15 u16 u91 u144)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 u92 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h648 d z u124
  exact h814 d u3 u96 u144 u16 u15 u100 u104 u113 u114 u115 u142 u143

private theorem h912 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 20 = .C) → (¬ (w 24 = .U)) → (w 0 = .U) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u100 : (¬ (w 24 = .G)) := fun z => h589 d x1 z u236
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x3 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h108 d z u9 u116
  have u5 : (¬ (w 1 = .A)) := fun z => h64 d x3 z u105
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d x0 z u242
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z x2 u99 u100)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h100 d x3 u97 z)
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x4
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u8 : (¬ (w 1 = .G)) := fun z => h134 d z x1 u122
  have u7 : (¬ (w 1 = .C)) := fun z => h141 d z x0 u124
  exact h2 d u5 u6 u7 u8

private theorem h913 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 0 = .U) → False := by
  intro x0 x1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x1 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u128 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h155 d u9 x0 z)
  have u112 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h92 d x1 u85 z)
  exact h638 d u112 u128

private theorem h916 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 0 = .U) → False := by
  intro x0 x1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x1 z)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h179 d u9 x0 z)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h104 d x1 u101 z)
  exact h651 d u115 u134

private theorem h917 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 20 = .U)) → (¬ (w 20 = .A)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h209 d x0 z u141
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  exact h21 d x2 x1 u83 u84

private theorem h918 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .U)) → (¬ (w 20 = .A)) → (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x0 x1
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d x2 x3 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d u16 z u141
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  exact h21 d x1 x0 u83 u84

private theorem h920 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .G)) → (w 22 = .A) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h911 d z x2 x3 x4)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h913 d z u2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x1 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h175 d u9 u82 z)
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x3
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u93 : (¬ (w 23 = .A)) := fun z => h619 d z u102 u244
  have u94 : (¬ (w 23 = .U)) := fun z => h607 d x1 z u241
  have u90 : (¬ (w 22 = .U)) := fun z => h916 d z u2
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x2 x3 x4
  have u98 : (¬ (w 24 = .U)) := fun z => h187 d u9 z u136
  have u6 : (¬ (w 1 = .U)) := fun z => h108 d z u9 u116
  have u5 : (¬ (w 1 = .A)) := fun z => h64 d u2 z u105
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x2 x3 x4
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h673 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z x0)
  have u7 : (¬ (w 1 = .C)) := fun z => h787 d z x0 u90 u97 u14 u91 u123 u126 u143 u144
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h213 d u15 z u142
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d u15 z u143
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  exact h893 d u8 u99 u95 u15 u83 u91 x3 u237

private theorem h921 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h911 d z x1 x2 x3)
  have u14 : (¬ (w 3 = .U)) := fun z => h913 d z u2
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x1 x2 x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h187 d u9 z u136
  have u6 : (¬ (w 1 = .U)) := fun z => h108 d z u9 u116
  have u5 : (¬ (w 1 = .A)) := fun z => h64 d u2 z u105
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h175 d u9 u82 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h920 d z x0 x1 x2 x3)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u8 : (¬ (w 1 = .G)) := fun z => h138 d z u87 u123
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d u5 u6 z u8)
  exact h149 d u7 u100 u126

private theorem h922 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 21) (w 22)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h868 d z x0 x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h877 d z x0 x1 x2
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h911 d z x0 x1 x2)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h64 d u2 z u105
  have u6 : (¬ (w 1 = .U)) := fun z => h108 d z u9 u116
  have u98 : (¬ (w 24 = .U)) := fun z => h187 d u9 z u136
  have u90 : (¬ (w 22 = .U)) := fun z => h916 d z u2
  have u89 : (¬ (w 22 = .A)) := fun z => h921 d z x0 x1 x2
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d u92 z u242
  have u83 : (¬ (w 20 = .C)) := fun z => h912 d u92 z u98 u2 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h222 d z u103 u144
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h838 d u83 z u16 u84 u100 u91 x1 x2)
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u82 : (¬ (w 20 = .U)) := fun z => h588 d z u97 u236
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h100 d u2 u97 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h917 d u15 u82 z)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h88 d u2 u81 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h141 d z u92 u124
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d u5 u6 u7 z)
  exact h114 d u8 u15 u117

private theorem h923 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .U)) → (w 1 = .G) → (w 22 = .G) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x2 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h154 d x1 u103 z)
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h664 d u127 z
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z x1 u105
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x6
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x2 z
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d x2 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z x0 u99 u100)
  have u10 : (¬ (w 2 = .U)) := fun z => h188 d z u97 u136
  have u82 : (¬ (w 20 = .U)) := fun z => h588 d z u97 u236
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  have u83 : (¬ (w 20 = .C)) := fun z => h912 d x2 z x0 u2 x5
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h838 d u83 z x4 u84 u100 x3 x5 x6)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d x1 u15 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h88 d u2 u81 z)
  exact h634 d u111 u117

private theorem h924 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 22 = .G) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x1 z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z x0 u105
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h154 d x0 u103 z)
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h664 d u127 z
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h923 d z x0 x1 x2 x3 x4 x5)
  have u9 : (¬ (w 2 = .A)) := fun z => h187 d z u98 u136
  have u81 : (¬ (w 20 = .A)) := fun z => h587 d z u98 u236
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u83 : (¬ (w 20 = .C)) := fun z => h909 d x0 u4 z u2 x2 u136 x4 u144
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h838 d u83 z x3 u84 u100 x2 x4 x5)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h87 d u1 u82 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d x0 u15 z)
  exact h634 d u111 u117

private theorem h925 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .U) → (¬ (Compatible (w 0) (w 24))) → (¬ (w 0 = .C)) → (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (w 22 = .G) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x5 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x5 z)
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x6
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u13 : (¬ (w 3 = .A)) := fun z => h215 d z x0 u143
  have u81 : (¬ (w 20 = .A)) := fun z => h587 d z x0 u236
  have u1 : (¬ (w 0 = .A)) := fun z => h99 d z x0 x1
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x2 u4)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h913 d z u2
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h187 d u9 x0 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h175 d u9 u82 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h783 d u103 u13 x4 u14 x3 z u127 x7)
  exact h657 d u123 u133

private theorem h926 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (w 22 = .G) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u8 : (¬ (w 1 = .G)) := fun z => h924 d z x2 x4 x5 x6 x7
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x7
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x2 z
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d x2 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x6
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x6
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d x0 x1 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h109 d u7 z u116
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 x2 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  have u98 : (¬ (w 24 = .U)) := fun z => h925 d z u114 u3 x0 x1 x2 x6 u144
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u14 : (¬ (w 3 = .U)) := fun z => h216 d z u97 u143
  have u2 : (¬ (w 0 = .U)) := fun z => h100 d z u97 u114
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u13 : (¬ (w 3 = .A)) := fun z => h802 d z u1
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z x5)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  exact h896 d u7 x3 u3 u100 u84 u88 u83 u2 x4 u236 u237

private theorem h927 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (w 2 = .G) → (¬ (w 24 = .C)) → (Compatible (w 21) (w 24)) → (¬ (w 20 = .G)) → (¬ (w 1 = .G)) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h840 d x0 x8 x2 x4 x6 x5 x1 x7 z x9 x3)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h838 d z x0 x8 x4 x6 x7 x9 x3)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x9
  exact h178 d x1 u83 u133

private theorem h928 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 22 = .G) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u8 : (¬ (w 1 = .G)) := fun z => h924 d z x1 x2 x3 x4 x5
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h626 d z u103 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 u237
  have u99 : (¬ (w 24 = .C)) := fun z => h614 d x1 z u242
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z x0
  exact h927 d u15 u12 u99 x5 u84 u8 u100 x2 x3 x4

private theorem h929 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x0 z
  have u3 : (¬ (w 0 = .C)) := fun z => h928 d z x0 x2 x3 x4 x5
  have u5 : (¬ (w 1 = .A)) := fun z => h774 d z u4 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h799 d z u4 u3
  exact h926 d u5 u6 x0 x1 x2 x3 x4 x5

private theorem h931 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 3 = .A)) → (w 22 = .A) → (¬ (w 3 = .G)) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h217 d z x0 x6
  have u95 : (¬ (w 23 = .C)) := fun z => h617 d z x0 u243
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d x3 z u15 x5)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h902 d x2 x4 x1 u95 z)
  exact h913 d u14 u2

private theorem h932 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 22 = .G)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x4 x5 x3)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 x7
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x0 x6)
  have u10 : (¬ (w 2 = .U)) := fun z => h910 d x3 z x2 x1 x4 x0 x6 x5 x7
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  exact h1 d u1 u2 x2 x1

private theorem h933 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h929 d z x2 x3 x4 x5 x6
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x2 x3 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x6
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x5
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x5
  have u100 : (¬ (w 24 = .G)) := fun z => h931 d z x0 x1 u13 u89 x4 u143
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u84 : (¬ (w 20 = .G)) := fun z => h590 d z u99 u236
  have u96 : (¬ (w 23 = .G)) := fun z => h618 d z u99 u243
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h847 d u89 u96 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h932 d z x0 x1 u92 x2 x3 x4 u144)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h917 d u15 z u81)
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u8 : (¬ (w 1 = .G)) := fun z => h893 d z u99 u95 u15 u83 x3 x5 u237
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d x0 u8 z x1)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h896 d u7 x2 x1 u100 u84 u88 u83 z x3 u236 u237)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  exact h175 d u9 u82 u133

private theorem h934 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 0 = .G) → (¬ (w 20 = .A)) → (w 22 = .A) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x1 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d x1 z u105
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x3 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d x3 z u242
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x0 z u143
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h917 d x0 z x2)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d x1 u99 z)
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x4
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u5 : (¬ (w 1 = .A)) := fun z => h131 d z u82 u122
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z x3 u124
  exact h2 d u5 u6 u7 u8

private theorem h935 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .G)) → (w 3 = .U) → (w 0 = .G) → (¬ (w 24 = .A)) → (¬ (w 24 = .U)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x8
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d x3 x4 z x0)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h806 d x1 z x0 x6 x7 x8)
  have u96 : (¬ (w 23 = .G)) := fun z => h618 d z u99 u243
  exact h906 d x2 x5 u96 u83 x6 u144

private theorem h936 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h929 d z x1 x2 x3 x4 x5
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 x2 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x5
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h933 d z x0 x1 x2 x3 x4 x5)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u15 : (¬ (w 3 = .C)) := fun z => h934 d z u4 u81 u89 x4
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 x3)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h935 d z u14 u4 u97 u98 x1 x2 x4 x5)
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h189 d u11 u100 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z u100 u236
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 u83 u15 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h590 d u84 z u236
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h659 d z u133 x4
  exact h829 d u4 x2 u92 u99 u83 u15 u7 x0 u126 u127 u143 u144

private theorem h938 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (w 3 = .U) → (w 0 = .C) → (¬ (w 20 = .A)) → (w 22 = .A) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x1 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x2 z u105
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z x0 x5
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d x2 x0 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d x3 u82 u83 z)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d x2 u84 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z x4 u124
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  exact h111 d u5 x1 u117

private theorem h939 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x3
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u92 : (¬ (w 22 = .G)) := fun z => h929 d z x0 x1 x2 x3 x4
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x0 x1 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h936 d z x0 x1 x2 x3 x4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z u3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 x2)
  have u100 : (¬ (w 24 = .G)) := fun z => h938 d z u14 u3 u81 u89 u236
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u84 : (¬ (w 20 = .G)) := fun z => h590 d z u99 u236
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 u99 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h849 d u84 u15 x4 u100 u8 u12 x1 x2 z x3)
  exact h664 d u127 u136

private theorem h940 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .G)) → (w 0 = .C) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x1 z u105
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x1 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h939 d z x2 x3 x4 x5)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z x0)
  have u84 : (¬ (w 20 = .G)) := fun z => h590 d z u99 u236
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 u99 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h849 d u84 u15 x5 x0 u8 u12 x2 x3 z x4)
  exact h664 d u127 u136

private theorem h941 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h939 d z x1 x2 x3 x4)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x3
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d x0 z u105
  have u15 : (¬ (w 3 = .C)) := fun z => h841 d z x0
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 x2)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h940 d z x0 x1 x2 x3 x4)
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z u100 u236
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d x0 u100 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z u83)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d x0 u84 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h887 d u90 z u124 u7 u8 x2 u15 u144)
  exact h634 d u111 u117

private theorem h942 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (w 0 = .G) → (w 3 = .A) → (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x1 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u92 : (¬ (w 22 = .G)) := fun z => h899 d z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d x1 z u105
  have u83 : (¬ (w 20 = .C)) := fun z => h589 d z x0 x5
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h189 d u11 x0 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x1 u83 x3 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  exact h842 d x2 u123 u92 u7 u8 x4 u127 x6

private theorem h943 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (w 0 = .C)) → (¬ (w 20 = .U)) → (w 22 = .U) → (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 3) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x3 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 x7
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d x3 z
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d x3 z u242
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x0 x5)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u81 : (¬ (w 20 = .A)) := fun z => h575 d z u86 u233
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 x1 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u8 : (¬ (w 1 = .G)) := fun z => h110 d z u11 u116
  have u100 : (¬ (w 24 = .G)) := fun z => h942 d z u4 u13 x0 x4 x6 x7
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u84 : (¬ (w 20 = .G)) := fun z => h590 d z u99 x6
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d u4 u99 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 x2 z u84)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d u4 u83 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h887 d x3 z u124 u7 u8 x5 x0 x7)
  exact h634 d u111 u117

private theorem h944 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h939 d z x0 x1 x2 x3)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h612 d u90 z u242
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u82 : (¬ (w 20 = .U)) := fun z => h592 d z u101 u237
  have u98 : (¬ (w 24 = .U)) := fun z => h624 d z u101 u245
  have u3 : (¬ (w 0 = .C)) := fun z => h941 d z x0 x1 x2 x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h943 d z u3 u82 u90 x0 x1 u236 u144)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d u15 z u143
  have u83 : (¬ (w 20 = .C)) := fun z => h577 d z u88 u233
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h894 d u90 z u15 u83 u2 x0 x2 u237)
  exact h618 d u96 u99 u243

private theorem h946 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .U)) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (w 22 = .C) → (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x3 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x3
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x3 z u242
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z x0 x2 x4)
  have u7 : (¬ (w 1 = .C)) := fun z => h873 d x4 x0 z u3 u99 x1 x2 u100 x5
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z x1)
  have u142 : (Compatible (w 3) (w 23)) := Classical.byContradiction (fun z => h870 d u7 x1 x2 x3 z x5)
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h582 d u84 x3 z)
  exact h672 d u142 u234

private theorem h947 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .G)) → (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h944 d z x0 x1 x2)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d u91 z u242
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z u91
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z u104 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h946 d z u83 u15 u91 x0 x1)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d u14 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h582 d u84 u91 z)
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h672 d z u234
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h870 d z u83 u15 u91 u142 x1)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d u7 u104 z)
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h872 d u14 u7 u3 u83 u100 z x1)
  exact h664 d u127 u136

private theorem h948 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 3 = .G) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x1 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x1 z u141
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h208 d x0 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h576 d z u85 u233
  exact h21 d u81 u82 u83 u84

private theorem h949 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 23 = .A) → (w 20 = .A) → (w 22 = .C) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x3
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x3 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x4 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d x0 x4 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d x0 u104 z)
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u2 : (¬ (w 0 = .U)) := fun z => h88 d z x2 u111
  have u10 : (¬ (w 2 = .U)) := fun z => h184 d z x1 u135
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h950 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 22 = .C) → (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (¬ (w 20 = .C)) → (w 21 = .C) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x1
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x1 z u242
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d x0 x1 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h826 d x5 x0 x2 u100 x3 x4 u3 z x6)
  exact h644 d u114 u124

private theorem h951 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 24 = .C)) → (w 3 = .G) → (¬ (Compatible (w 20) (w 24))) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x2 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x2 z
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x2 z u141
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h609 d x0 z u241
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x0 z u242
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x0
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u8 : (¬ (w 1 = .G)) := fun z => h950 d z x0 u4 x1 u83 u87 x3
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d u7 x2 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d u7 u104 z)
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h664 d u127 z
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h875 d z u4 x0 u136)
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h642 d u114 u117 z
  have u2 : (¬ (w 0 = .U)) := fun z => h876 d z u111 u84 u135 u95 u83 u96 u235
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h87 d u1 z u111
  have u97 : (¬ (w 24 = .A)) := fun z => h188 d u10 z u136
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x1 u100)
  exact h587 d u81 u98 x3

private theorem h952 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u98 : (¬ (w 24 = .U)) := fun z => h587 d x0 z x5
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d x0 z x6
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 x4 x1)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (¬ (w 22 = .U)) := fun z => h612 d z u97 u242
  exact h23 d u89 u90 x2 x3

private theorem h953 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .G)) → (¬ (w 22 = .C)) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (¬ (w 22 = .G)) → (¬ (w 24 = .C)) → (¬ (Compatible (w 20) (w 24))) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h952 d z x0 x1 x4 x5 x6 x7
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 x3 x2)
  have u97 : (¬ (w 24 = .A)) := fun z => h588 d u82 z x6
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z x7
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x5 x0)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (¬ (w 22 = .A)) := fun z => h611 d z u98 u242
  exact h23 d u89 u90 x1 x4

private theorem h954 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (¬ (w 0 = .C)) → (¬ (w 22 = .G)) → (w 3 = .G) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x4
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x4
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d x3 z u143
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x3 z u141
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x3 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u14 : (¬ (w 3 = .U)) := fun z => h948 d z x3
  have u91 : (¬ (w 22 = .C)) := fun z => h951 d z u99 x3 u236
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h953 d z u91 u14 u13 x2 u99 u236 x5)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x3 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d x0 x3 z)
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u126 : (Compatible (w 1) (w 24)) := Classical.byContradiction (fun z => h149 d x0 u100 z)
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h650 d z u126
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h659 d u126 z x4
  exact h860 d u133 u111 u84 u83 x2 u4 u91 x1 u115 x5

private theorem h957 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (¬ (w 0 = .C)) → (w 24 = .G) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (w 0 = .G)) → (w 21 = .C) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d x0 z x8
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h878 d x1 x2 x5 x6 x0 z x7)
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (¬ (w 22 = .U)) := fun z => h916 d z u2
  exact h23 d u89 u90 x3 x4

private theorem h958 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 22 = .G)) → (w 3 = .G) → (Compatible (w 21) (w 23)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x3
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x3
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d x2 z u143
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x2 z u141
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x2 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u14 : (¬ (w 3 = .U)) := fun z => h948 d z x2
  have u91 : (¬ (w 22 = .C)) := fun z => h951 d z u99 x2 u236
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h953 d z u91 u14 u13 x1 u99 u236 x4)
  have u95 : (¬ (w 23 = .C)) := fun z => h617 d z u100 u243
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x2 z
  have u7 : (¬ (w 1 = .C)) := fun z => h954 d z x0 x1 x2 x3 x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 x0)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u81 : (¬ (w 20 = .A)) := fun z => h957 d z x0 u100 u91 x1 u4 u87 x3 x4
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h175 d z u82 u133
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 x1)
  exact h902 d x0 u89 u4 u95 u2

private theorem h959 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (¬ (w 1 = .C)) → (¬ (Compatible (w 1) (w 22))) → (¬ (Compatible (w 1) (w 20))) → (¬ (w 1 = .G)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d x0 z x7
  have u5 : (¬ (w 1 = .A)) := fun z => h131 d z x0 x3
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x1 x4)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x5 x6)
  exact h140 d u6 u89 x2

private theorem h960 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 21) (w 23)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x1
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h681 d z x0
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h764 d z x0
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h922 d z x0 x1
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h947 d z x0 x1)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d u16 z u141
  have u99 : (¬ (w 24 = .C)) := fun z => h218 d u16 z u143
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u92 : (¬ (w 22 = .G)) := fun z => h597 d u87 z u238
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u14 : (¬ (w 3 = .U)) := fun z => h948 d z u16
  have u91 : (¬ (w 22 = .C)) := fun z => h951 d z u99 u16 u236
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h953 d z u91 u14 u13 u92 u99 u236 u237)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h958 d z u92 u16 x0 u237)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h65 d u3 z u105
  have u122 : (¬ (Compatible (w 1) (w 20))) := fun z => h643 d u114 z x0
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h644 d u114 z
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u82 : (¬ (w 20 = .U)) := fun z => h959 d z u7 u124 u122 u8 u91 u92 u237
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d u81 z u237
  have u6 : (¬ (w 1 = .U)) := fun z => h132 d z u81 u122
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  exact h139 d u5 u90 u124

private theorem h961 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (w 23 = .G)) → (w 3 = .G) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d x0 z x5
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x1 x2)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h608 d u90 z u241
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h579 d x0 u90 z)
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h672 d z u234
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z x3)
  exact h214 d x4 u95 u142

private theorem h962 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (¬ (w 23 = .G)) → (w 3 = .G) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x3 z u141
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x3 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u14 : (¬ (w 3 = .U)) := fun z => h948 d z x3
  have u81 : (¬ (w 20 = .A)) := fun z => h961 d z x0 x1 x2 x3 x4
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z x4
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x0 x1)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h847 d u89 x2 z)
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h580 d u82 u89 z)
  have u142 : (Compatible (w 3) (w 23)) := Classical.byContradiction (fun z => h214 d x3 u95 z)
  exact h672 d u142 u234

private theorem h963 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 23 = .U) → (w 20 = .U) → (w 22 = .C) → (¬ (w 0 = .G)) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x3
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d x0 x3 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d x0 x5 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z x1 u113
  have u9 : (¬ (w 2 = .A)) := fun z => h175 d z x2 u133
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 x4)
  exact h28 d u2 u9

private theorem h964 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (w 20 = .U) → (w 22 = .C) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x2
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x3 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h963 d z x0 x1 x2 u4 u87
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d u7 x3 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d u7 u104 z)
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u1 : (¬ (w 0 = .A)) := fun z => h87 d z x1 u111
  have u9 : (¬ (w 2 = .A)) := fun z => h183 d z x0 u135
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  exact h28 d u2 u9

private theorem h965 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (Compatible (w 20) (w 23)) → (w 22 = .C) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x3 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h113 d x0 x3 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h153 d x0 u104 z)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h642 d z u117 x1
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h664 d u127 z
  exact h875 d u114 u4 x2 u136

private theorem h966 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .C) → (Compatible (w 7) (w 9)) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z x1
  have u159 : (¬ (Compatible (w 5) (w 18))) := fun z => h712 d z x1
  have u24 : (¬ (w 5 = .G)) := fun z => h282 d z x0 u159
  have u28 : (¬ (w 6 = .G)) := fun z => h318 d z x0 u168
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d x3 z x4 u24)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d x2 z x5 u28)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  exact h292 d u26 u29 u162

private theorem h967 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 7) (w 9)) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u159 : (¬ (Compatible (w 5) (w 18))) := fun z => h712 d z x0
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z x0
  have u75 : (¬ (w 18 = .C)) := fun z => h966 d z x0 x1 x2 x3 x4
  have u36 : (¬ (w 8 = .G)) := fun z => h46 d z u75
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x5 z x6 u36)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h280 d z u73 u159
  have u26 : (¬ (w 6 = .U)) := fun z => h316 d z u73 u168
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d x2 u22 x3 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d x1 u26 x4 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  exact h294 d u28 u31 u162

private theorem h968 {w : Sequence 26} (d : UniqueDesigns w target) : (w 18 = .A) → (¬ (Compatible (w 5) (w 18))) → (¬ (Compatible (w 6) (w 18))) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u22 : (¬ (w 5 = .U)) := fun z => h280 d z x0 x1
  have u26 : (¬ (w 6 = .U)) := fun z => h316 d z x0 x2
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d x4 u22 x5 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d x3 u26 x6 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  exact h294 d u28 u31 u162

private theorem h969 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 5) (w 18))) → (¬ (Compatible (w 6) (w 18))) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u73 : (¬ (w 18 = .A)) := fun z => h968 d z x0 x1 x2 x3 x4 x5
  have u34 : (¬ (w 8 = .U)) := fun z => h44 d z u73
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x6 u34 x7 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h282 d z u75 x0
  have u28 : (¬ (w 6 = .G)) := fun z => h318 d z u75 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d x3 z x4 u24)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d x2 z x5 u28)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  exact h292 d u26 u29 u162

private theorem h970 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (¬ (Compatible (w 7) (w 8))) → (¬ (Compatible (w 6) (w 18))) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u29 : (¬ (w 7 = .A)) := fun z => h292 d x0 z u162
  have u73 : (¬ (w 18 = .A)) := fun z => h316 d x0 z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h40 d z u29
  have u34 : (¬ (w 8 = .U)) := fun z => h44 d z u73
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d x3 u22 x4 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x5 u34 x6 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  exact h333 d u31 u36 x1

private theorem h971 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 6) (w 18))) → (¬ (w 6 = .A)) → (¬ (w 8 = .C)) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → (¬ (w 8 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u159 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h969 d z x0 x1 x3 x4 x5 x6 x2)
  have u172 : (¬ (Compatible (w 7) (w 8))) := fun z => h711 d u159 z
  have u26 : (¬ (w 6 = .U)) := fun z => h970 d z u172 x0 x3 x4 x6 x2
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d x1 u26 x5 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h294 d u28 z u162
  have u75 : (¬ (w 18 = .C)) := fun z => h318 d u28 z x0
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  have u36 : (¬ (w 8 = .G)) := fun z => h46 d z u75
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d x3 z x4 u24)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x6 z x2 u36)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  exact h331 d u29 u34 u172

private theorem h972 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .A) → (¬ (Compatible (w 7) (w 8))) → (¬ (Compatible (w 7) (w 9))) → (¬ (w 9 = .A)) → (¬ (w 8 = .A)) → (¬ (w 9 = .C)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u34 : (¬ (w 8 = .U)) := fun z => h331 d x0 z x1
  have u38 : (¬ (w 9 = .U)) := fun z => h335 d x0 z x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x4 u34 x6 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d x3 u38 x5 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  exact h430 d u40 u75 u196

private theorem h974 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (Compatible (w 6) (w 18)) → (¬ (w 9 = .A)) → (¬ (w 8 = .A)) → (¬ (w 9 = .C)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d x1 z
  have u172 : (¬ (Compatible (w 7) (w 8))) := fun z => h717 d x1 z
  have u36 : (¬ (w 8 = .G)) := fun z => h333 d x0 z u172
  have u40 : (¬ (w 9 = .G)) := fun z => h337 d x0 z u173
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x3 z x5 u36)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d x2 z x4 u40)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  exact h428 d u38 u73 u196

private theorem h976 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (¬ (w 6 = .C)) → (w 19 = .C) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h263 d x0 z u155
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h283 d x0 x3 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h291 d z u30 u162
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x1 z)
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  exact h322 d u28 x2 u169

private theorem h977 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (¬ (Compatible (w 7) (w 8))) → (Compatible (w 2) (w 6)) → (Compatible (w 9) (w 21)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → (Compatible (w 18) (w 20)) → (w 0 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h122 d x8 x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h333 d x0 z x1
  have u108 : (¬ (Compatible (w 0) (w 8))) := fun z => h630 d z u119 x2 x3 x6
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x4 z x5 u36)
  exact h75 d x7 u34 u108

private theorem h979 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 4 = .G) → False := by
  intro x0 x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d x0 z)
  have u145 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h226 d x1 x0 z)
  have u176 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h350 d u32 u79 z)
  exact h690 d u145 u176

private theorem h980 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (w 7 = .C) → (¬ (w 6 = .A)) → (¬ (w 5 = .A)) → (¬ (w 6 = .C)) → (¬ (w 9 = .C)) → (¬ (w 8 = .C)) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h971 d z x2 x6 x3 x7 x4 x0)
  have u172 : (¬ (Compatible (w 7) (w 8))) := fun z => h717 d u168 z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h974 d x1 u168 z x0 x5 x6)
  have u36 : (¬ (w 8 = .G)) := fun z => h333 d x1 z u172
  have u34 : (¬ (w 8 = .U)) := fun z => h360 d z u37 u179
  exact h9 d x0 u34 x6 u36

private theorem h981 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 9 = .C)) → (w 19 = .C) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h359 d x0 z u179
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h383 d x0 x3 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h427 d z u74 u196
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d u37 u38 x1 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  exact h434 d u40 x2 u197

private theorem h982 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (Compatible (w 13) (w 15)) → (¬ (w 12 = .C)) → (¬ (w 12 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z x1
  have u208 : (¬ (Compatible (w 11) (w 16))) := fun z => h753 d z x1
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d x0 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h475 d x0 z u208
  have u49 : (¬ (w 12 = .A)) := fun z => h483 d z u54 u210
  have u57 : (¬ (w 14 = .A)) := fun z => h55 d z u66
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 x3 x2 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 x5 x4 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h498 d u52 z u213
  exact h58 d u60 u67

private theorem h983 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 13) (w 15)) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u208 : (¬ (Compatible (w 11) (w 16))) := fun z => h753 d z x0
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z x0
  have u45 : (¬ (w 11 = .A)) := fun z => h982 d z x0 x1 x3 x5 x6
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x4 x2 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h478 d u48 z u208
  have u52 : (¬ (w 12 = .G)) := fun z => h486 d z u55 u210
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d z x3 x1 u52)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z x6 x5 u60)
  have u66 : (¬ (w 16 = .U)) := fun z => h495 d u49 z u213
  exact h55 d u57 u66

private theorem h984 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .U) → (¬ (Compatible (w 11) (w 16))) → (¬ (Compatible (w 12) (w 16))) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u45 : (¬ (w 11 = .A)) := fun z => h475 d z x0 x1
  have u49 : (¬ (w 12 = .A)) := fun z => h495 d z x0 x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x6 x4 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 x5 x3 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  exact h486 d u52 u55 u210

private theorem h985 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 11) (w 16))) → (¬ (Compatible (w 12) (w 16))) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u66 : (¬ (w 16 = .U)) := fun z => h984 d z x0 x1 x2 x3 x4 x5
  have u57 : (¬ (w 14 = .A)) := fun z => h55 d z u66
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 x7 x6 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d u60 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h478 d z u67 x0
  have u52 : (¬ (w 12 = .G)) := fun z => h498 d z u67 x1
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x5 x3 u48)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d z x4 x2 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  exact h483 d u49 u54 u210

private theorem h986 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 12) (w 16))) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h505 d z x0 x1
  have u52 : (¬ (w 12 = .G)) := fun z => h498 d z u67 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h54 d z u55
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d z x5 x3 u52)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x6 x4 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h483 d u49 z u210
  exact h51 d u45 u54

private theorem h987 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 12) (w 16))) → (¬ (w 12 = .C)) → (¬ (w 14 = .U)) → (¬ (w 11 = .C)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (¬ (w 14 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h985 d z x0 x1 x3 x4 x5 x6 x2)
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h752 d u208 z
  have u60 : (¬ (w 14 = .G)) := fun z => h986 d z u215 x0 x1 x3 x4 x5
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z x2 x6 u60)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h504 d z u57 u215
  have u49 : (¬ (w 12 = .A)) := fun z => h495 d z u66 x0
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 x4 x1 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x5 x3 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h486 d u52 z u210
  exact h54 d u48 u55

private theorem h988 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 13) (w 15))) → (¬ (w 11 = .C)) → (¬ (w 11 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h504 d z x0 x1
  have u61 : (¬ (w 15 = .A)) := fun z => h523 d z u66 u220
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 x6 x5 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x4 x3 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h509 d z u64 x2
  exact h54 d u48 u55

private theorem h989 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 13) (w 17)) → (Compatible (w 16) (w 17)) → (w 10 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h746 d z x1
  have u63 : (¬ (w 15 = .C)) := fun z => h462 d x2 z u204
  have u203 : (¬ (Compatible (w 10) (w 14))) := fun z => h745 d z x1
  have u59 : (¬ (w 14 = .C)) := fun z => h458 d x2 z u203
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h734 d z x1
  have u62 : (¬ (w 15 = .U)) := fun z => h415 d x3 z u193
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h732 d z x1
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d x3 z u192
  have u189 : (¬ (Compatible (w 9) (w 11))) := fun z => h726 d z x0
  have u190 : (¬ (Compatible (w 9) (w 12))) := fun z => h728 d z x0
  have u201 : (¬ (Compatible (w 10) (w 11))) := fun z => h742 d z x0
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h743 d z x0
  have u46 : (¬ (w 11 = .U)) := fun z => h399 d x3 z u189
  have u50 : (¬ (w 12 = .U)) := fun z => h403 d x3 z u190
  have u47 : (¬ (w 11 = .C)) := fun z => h450 d x2 z u201
  have u51 : (¬ (w 12 = .C)) := fun z => h454 d x2 z u202
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h983 d z u51 u47 u50 u46 u59 u58
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h987 d z u51 u58 u47 u50 u46 u59)
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h756 d u213 z
  have u57 : (¬ (w 14 = .A)) := fun z => h988 d z u215 u216 u47 u46 u63 u62
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 u58 u59 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d u60 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h505 d z u60 u215
  have u64 : (¬ (w 15 = .G)) := fun z => h526 d z u67 u220
  have u48 : (¬ (w 11 = .G)) := fun z => h54 d z u55
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z u62 u63 u64)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h508 d z u61 u216
  exact h51 d u45 u54

private theorem h990 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (Compatible (w 12) (w 16)) → (¬ (w 13 = .G)) → (¬ (w 15 = .C)) → (¬ (w 15 = .U)) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d x1 z
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h756 d x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z x2
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h505 d z x0 u215
  have u64 : (¬ (w 15 = .G)) := fun z => h526 d z u67 u220
  have u48 : (¬ (w 11 = .G)) := fun z => h54 d z u55
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z x4 x3 u64)
  have u54 : (¬ (w 13 = .U)) := fun z => h508 d z u61 u216
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d z u54 u55 x2)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d u45 z u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h484 d z u53 u210
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h399 d x9 u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h468 d u46 z u206
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x7 x5 z u189 x10 x11
  have u52 : (¬ (w 12 = .G)) := fun z => h502 d z x6 u214
  have u51 : (¬ (w 12 = .C)) := fun z => h370 d x8 z u181
  exact h13 d u49 u50 u51 u52

private theorem h991 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h399 d x5 x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h468 d x0 z u206
  have u50 : (¬ (w 12 = .U)) := fun z => h484 d z u53 u210
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x3 x1 z u189 x6 x7
  have u52 : (¬ (w 12 = .G)) := fun z => h502 d z x2 u214
  have u51 : (¬ (w 12 = .C)) := fun z => h370 d x4 z u181
  exact h13 d u49 u50 u51 u52

private theorem h992 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (w 14 = .A) → (¬ (w 11 = .C)) → (¬ (w 15 = .C)) → (¬ (w 14 = .C)) → (¬ (w 15 = .U)) → (¬ (w 14 = .U)) → (¬ (w 11 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h983 d z x1 x3 x0 x8 x5 x7
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h987 d z x1 x7 x3 x0 x8 x5)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h988 d x2 z u216 x3 x8 x4 x6)
  exact h756 d u213 u215

private theorem h993 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 14 = .A) → (Compatible (w 15) (w 17)) → (¬ (w 11 = .C)) → (¬ (w 11 = .U)) → (Compatible (w 10) (w 19)) → (w 18 = .C) → (Compatible (w 9) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u45 : (¬ (w 11 = .A)) := fun z => h467 d z x0 u206
  have u211 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h488 d x0 x1 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x4 x3 z)
  have u209 : (¬ (Compatible (w 11) (w 18))) := fun z => h739 d x7 x5 z u211 x2
  exact h482 d u48 x6 u209

private theorem h994 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (¬ (w 11 = .C)) → (¬ (w 11 = .U)) → (w 10 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u202 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h454 d x3 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h470 d z x0 u206
  have u191 : (¬ (Compatible (w 9) (w 13))) := fun z => h730 d z u202
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x2 x1 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h407 d x4 z u191
  exact h51 d u45 u54

private theorem h995 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (Compatible (w 15) (w 17)) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 15 = .C)) → (¬ (w 14 = .C)) → (¬ (w 15 = .U)) → (¬ (w 14 = .U)) → (¬ (w 11 = .U)) → (Compatible (w 10) (w 19)) → (w 18 = .C) → (Compatible (w 9) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u50 : (¬ (w 12 = .U)) := fun z => h993 d z x0 x1 x3 x8 x9 x10 x11
  exact h992 d u50 x2 x0 x3 x4 x5 x6 x7 x8

private theorem h996 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (¬ (w 12 = .C)) → (¬ (w 13 = .G)) → (¬ (w 15 = .C)) → (¬ (w 14 = .C)) → (¬ (w 15 = .U)) → (¬ (w 14 = .U)) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z x2
  have u46 : (¬ (w 11 = .U)) := fun z => h991 d z x7 x8 x9 x10 x11 x12 x13
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x0 z)
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h990 d x0 z x2 x3 x5 x7 x8 x9 x10 x11 x12 x13
  have u64 : (¬ (w 15 = .G)) := fun z => h526 d z u67 u220
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h987 d u213 x1 x6 u47 z u46 x4)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z x5 x3 u64)
  have u45 : (¬ (w 11 = .A)) := fun z => h467 d z u50 u206
  have u212 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h492 d u50 u61 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 u47 z)
  have u208 : (¬ (Compatible (w 11) (w 16))) := fun z => h751 d z u212
  exact h478 d u48 u67 u208

private theorem h997 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 16) (w 17)) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (w 10 = .G) → (Compatible (w 3) (w 18)) → (Compatible (w 9) (w 20)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x3 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h991 d z x1 u71 x4 x6 x7 x8 x9
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x6 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h732 d z x0
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h734 d z x0
  have u203 : (¬ (Compatible (w 10) (w 14))) := fun z => h745 d z x0
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h746 d z x0
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d x7 z u192
  have u62 : (¬ (w 15 = .U)) := fun z => h415 d x7 z u193
  have u59 : (¬ (w 14 = .C)) := fun z => h458 d x3 z u203
  have u63 : (¬ (w 15 = .C)) := fun z => h462 d x3 z u204
  have u217 : (¬ (Compatible (w 13) (w 17))) := fun z => h989 d z x0 x3 x7
  have u56 : (¬ (w 13 = .G)) := fun z => h514 d z u71 u217
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z u56
  have u51 : (¬ (w 12 = .C)) := fun z => h994 d z u47 u46 x3 x7
  have u60 : (¬ (w 14 = .G)) := fun z => h996 d z u51 u56 u63 u59 u62 u58 x1 u71 x4 x6 x7 x8 x9
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 u59 u60)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h995 d u57 z u51 u47 u63 u59 u62 u58 u46 x2 u75 x5
  have u61 : (¬ (w 15 = .A)) := fun z => h523 d z u66 u220
  have u64 : (¬ (w 15 = .G)) := fun z => h530 d z u71 u221
  exact h16 d u61 u62 u63 u64

private theorem h998 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (w 10 = .G) → False := by
  intro x0 x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x1 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d x0 z)
  have u201 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h450 d x1 x0 z)
  have u217 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h514 d u56 u71 z)
  exact h742 d u201 u217

private theorem h999 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (¬ (w 14 = .C)) → (¬ (w 11 = .U)) → (Compatible (w 10) (w 19)) → (w 10 = .G) → (w 18 = .C) → (Compatible (w 9) (w 20)) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x4
  have u51 : (¬ (w 12 = .C)) := fun z => h994 d z u47 x2 x4 x7
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x4 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h519 d x0 z u219
  have u194 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h419 d x7 u66 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h523 d z u66 u220
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h736 d u194 z
  have u63 : (¬ (w 15 = .C)) := fun z => h462 d x4 z u204
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 u62 u63 z)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h530 d u64 u71 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d x7 z u192
  exact h995 d x0 u221 u51 u47 u63 x1 u62 u58 x2 x3 x5 x6

private theorem h1000 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 14 = .U)) → (¬ (w 15 = .U)) → (¬ (w 15 = .C)) → (¬ (w 14 = .A)) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u46 : (¬ (w 11 = .U)) := fun z => h991 d z x7 x8 x9 x10 x11 x12 x13
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d x3 x0 x6 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d u60 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h996 d u60 x4 z x2 x6 x1 x0 x7 x8 x9 x10 x11 x12 x13)
  have u64 : (¬ (w 15 = .G)) := fun z => h526 d z u67 u220
  have u217 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h514 d u56 x8 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z x1 x2 u64)
  have u190 : (¬ (Compatible (w 9) (w 12))) := fun z => h728 d z u217
  have u50 : (¬ (w 12 = .U)) := fun z => h403 d x11 z u190
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h983 d z x4 x5 u50 u46 x6 x0
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h987 d z x4 x0 x5 u50 u46 x6)
  have u54 : (¬ (w 13 = .U)) := fun z => h508 d z u61 u216
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h756 d u213 z
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u55 : (¬ (w 13 = .C)) := fun z => h505 d z u60 u215
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 x5 z)
  exact h54 d u48 u55

private theorem h1001 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .U)) → (¬ (w 15 = .C)) → (Compatible (w 20) (w 23)) → (¬ (w 14 = .A)) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1000 d z x0 x1 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x2)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h411 d x11 u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h520 d u58 z u219
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d u192 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 x0 x1 z)
  exact h530 d u64 x8 u221

private theorem h1002 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (¬ (w 14 = .A)) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u193 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h415 d x6 x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h524 d x0 z u220
  have u184 : (¬ (Compatible (w 8) (w 16))) := fun z => h670 d x4 x3 z u193 x7 x8
  have u58 : (¬ (w 14 = .U)) := fun z => h56 d z u65
  have u67 : (¬ (w 16 = .C)) := fun z => h382 d x5 z u184
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d x1 u58 x2 z)
  exact h58 d u60 u67

private theorem h1003 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .U)) → (¬ (w 14 = .A)) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → (¬ (w 12 = .C)) → (¬ (w 11 = .C)) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (w 17 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h1001 d x0 z x2 x1 x4 x5 x6 x7 x8 x9 x10 x11 x3)
  have u183 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h378 d x10 u63 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h522 d z u63 u219
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h669 d x9 x7 u183 z x3 x2
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d x1 z x6 u60)
  exact h411 d x11 u58 u192

private theorem h1004 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (Compatible (w 3) (w 18)) → (Compatible (w 9) (w 20)) → (w 8 = .G) → (w 9 = .A) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x3 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x5 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x0 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h466 d x0 u79 z)
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h254 d x5 u71 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h991 d z u152 u71 x1 x3 x4 x6 x7
  have u223 : (¬ (Compatible (w 16) (w 17))) := fun z => h997 d z u152 u205 x0 x1 x2 x3 x4 x6 x7
  have u68 : (¬ (w 16 = .G)) := fun z => h538 d z u71 u223
  have u59 : (¬ (w 14 = .C)) := fun z => h57 d z u68
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h994 d z u47 u46 x0 x4
  have u57 : (¬ (w 14 = .A)) := fun z => h999 d z u59 u46 u205 x0 u75 x2 x4
  have u62 : (¬ (w 15 = .U)) := fun z => h1002 d z u57 u59 u152 x1 x3 x4 x6 x7
  exact h1003 d u62 u57 x7 x6 u51 u47 u59 u152 u71 x1 x3 x4

private theorem h1005 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .A)) → (¬ (w 6 = .C)) → (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x3 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h976 d z x1 u79 x6
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x3 z u148
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z u39 u79 x6
  have u147 : (¬ (Compatible (w 4) (w 8))) := fun z => h697 d z x2
  have u35 : (¬ (w 8 = .C)) := fun z => h234 d x3 z u147
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x3
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h967 d z x0 u21 u23 x1 u33 u35
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h971 d z x0 u35 u21 u23 x1 u33)
  have u31 : (¬ (w 7 = .C)) := fun z => h980 d u33 z x0 u21 x1 u39 u35 u23
  have u172 : (¬ (Compatible (w 7) (w 8))) := fun z => h717 d u168 z
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h331 d u29 z u172
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h972 d u29 u172 u173 z u33 u39 u35)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h395 d u37 z u188
  have u70 : (¬ (w 17 = .U)) := fun z => h423 d u37 z u195
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 x6 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h47 d z u70
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h206 d x7 u75 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h1004 d z u140 u198 u36 u37 x3 x4 x5
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d u43 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h366 d u36 u43 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h546 d u72 u75 z)
  exact h721 d u180 u225

private theorem h1006 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .C)) → (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .G) → (Compatible (w 20) (w 23)) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x3 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x3 z u148
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z u39 u79 x8
  have u147 : (¬ (Compatible (w 4) (w 8))) := fun z => h697 d z x2
  have u35 : (¬ (w 8 = .C)) := fun z => h234 d x3 z u147
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x5 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h976 d z x0 u79 x8
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1005 d z x0 x2 x3 x4 x7 x8 x9)
  have u130 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h164 d u10 u25 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h264 d z u25 u155
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h122 d x6 u31 z)
  have u172 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h977 d u31 z u130 x1 u33 u35 x2 x5 x6)
  have u108 : (¬ (Compatible (w 0) (w 8))) := fun z => h630 d z u119 u130 x1 x2
  have u159 : (¬ (Compatible (w 5) (w 18))) := fun z => h711 d z u172
  have u34 : (¬ (w 8 = .U)) := fun z => h75 d x5 z u108
  have u75 : (¬ (w 18 = .C)) := fun z => h282 d u24 z u159
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  exact h46 d u36 u75

private theorem h1007 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .G) → (w 24 = .A) → (w 23 = .A) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x2 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x2 z u148
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z u39 u79 x8
  have u147 : (¬ (Compatible (w 4) (w 8))) := fun z => h697 d z x1
  have u35 : (¬ (w 8 = .C)) := fun z => h234 d x2 z u147
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x2
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h584 d x8 x7 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1006 d z x0 x1 x2 x3 x4 x5 u235 x8 x9)
  have u138 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h198 d x9 u27 z)
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h230 d x2 u27 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h266 d z u27 u155
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u29 : (¬ (w 7 = .A)) := fun z => h351 d z x8 u177
  have u22 : (¬ (w 5 = .U)) := fun z => h40 d z u29
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h356 d u30 x6 z)
  have u187 : (¬ (Compatible (w 8) (w 23))) := fun z => h666 d u138 u178 z x0 x1
  have u34 : (¬ (w 8 = .U)) := fun z => h392 d z x7 u187
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d u27 u36 z)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h206 d x9 u75 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h430 d z u75 u196
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d u21 z u156
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u42 : (¬ (w 10 = .U)) := fun z => h395 d u37 z u188
  have u70 : (¬ (w 17 = .U)) := fun z => h423 d u37 z u195
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 x8 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h47 d z u70
  have u44 : (¬ (w 10 = .G)) := fun z => h1004 d z u140 u198 u36 u37 x2 x3 u235
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d u43 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h366 d u36 u43 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h546 d u72 u75 z)
  exact h721 d u180 u225

private theorem h1008 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (w 8 = .G) → (w 18 = .C) → False := by
  intro x0 x1 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x0 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h366 d x1 x0 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h546 d u72 x2 z)
  exact h721 d u180 u225

private theorem h1009 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h396 d z x0 u188
  have u37 : (¬ (w 9 = .A)) := fun z => h423 d z u70 u195
  exact h10 d u37 u38 x2 x1

private theorem h1010 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h395 d z x0 u188
  have u38 : (¬ (w 9 = .U)) := fun z => h424 d z u69 u195
  exact h10 d u37 u38 x2 x1

private theorem h1011 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 9 = .U) → (w 8 = .G) → (w 4 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x3
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h230 d x3 x0 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h266 d z x0 u155
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x0 x2 z)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u29 : (¬ (w 7 = .A)) := fun z => h351 d z x4 u177
  have u21 : (¬ (w 5 = .A)) := fun z => h267 d z x1 u156
  have u22 : (¬ (w 5 = .U)) := fun z => h40 d z u29
  exact h6 d u21 u22 u23 u24

private theorem h1012 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 8 = .G) → (w 18 = .C) → (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x4
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1011 d z x0 x1 x4 x7
  have u21 : (¬ (w 5 = .A)) := fun z => h976 d z u27 u79 x7
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1005 d z u27 x3 x4 x5 x6 x7 x8)
  have u22 : (¬ (w 5 = .U)) := fun z => h264 d z u25 u155
  have u164 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h299 d u25 x0 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u159 : (¬ (Compatible (w 5) (w 18))) := fun z => h710 d z u164
  exact h282 d u24 x2 u159

private theorem h1013 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 18 = .C) → (¬ (w 9 = .G)) → (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h206 d x8 x1 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x4 z u148
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z x2 u39
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z x2 u39
  have u43 : (¬ (w 10 = .C)) := fun z => h1008 d z x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d u41 u42 u43 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h1012 d z x0 x1 x3 x4 x5 x6 x7 x8
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 x2)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 x7 z)
  exact h1004 d u44 u140 u198 x0 u37 x4 x5 x6

private theorem h1014 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h360 d x0 z u179
  have u38 : (¬ (w 9 = .U)) := fun z => h428 d z u73 u196
  exact h10 d u37 u38 x2 x1

private theorem h1015 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 18) (w 20)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .G) → (w 24 = .A) → (w 23 = .A) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x1 z)
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h584 d x7 x6 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x8 z)
  have u147 : (¬ (Compatible (w 4) (w 8))) := fun z => h697 d z x0
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x0
  have u35 : (¬ (w 8 = .C)) := fun z => h234 d x1 z u147
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x1 z u148
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z u39 u79 x7
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h1007 d z x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u40 : (¬ (w 9 = .G)) := fun z => h442 d z u87 u199
  have u34 : (¬ (w 8 = .U)) := fun z => h1014 d z u40 u39
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  exact h1013 d u36 u75 u40 x0 x1 x2 u235 x7 x8

private theorem h1016 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 8 = .G) → False := by
  intro x0 x1
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d x0 z)
  have u159 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h282 d x0 u75 z)
  have u172 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h333 d u31 x1 z)
  exact h711 d u159 u172

private theorem h1017 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (¬ (w 8 = .C)) → (w 8 = .G) → (¬ (w 8 = .A)) → (w 4 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z x2
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x4
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1011 d z x0 x2 x4 x5
  have u21 : (¬ (w 5 = .A)) := fun z => h976 d z u27 u79 x5
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h264 d u22 z u155
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h335 d u29 x0 z)
  exact h967 d u173 u25 u21 u23 u27 x3 x1

private theorem h1019 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 4 = .G) → False := by
  intro x0 x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x1 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u147 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h234 d x1 x0 z)
  have u227 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h554 d u76 u79 z)
  exact h696 d u147 u227

private theorem h1020 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .G)) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (¬ (w 9 = .C)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x2 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h1008 d z x2 u75
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x4 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z x3 u79 x7
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z x4
  have u38 : (¬ (w 9 = .U)) := fun z => h1017 d z u35 x2 u33 x4 x7
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z x0 x3
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z x0 x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x3 x0)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d u41 u42 u43 z)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 x7 z)
  exact h1004 d u44 x1 u198 x2 u37 x4 x5 x6

private theorem h1021 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .C)) → (¬ (w 8 = .U)) → (w 4 = .G) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z x2
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x2 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h981 d z x0 u79 x5
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 x1 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h206 d x6 u75 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1020 d z u140 u36 x0 x2 x3 x4 x5)
  exact h430 d u40 u75 u196

private theorem h1022 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .G) → (w 24 = .A) → (w 23 = .A) → (w 20 = .U) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x2 z)
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h584 d x6 x5 z)
  have u228 : (¬ (Compatible (w 18) (w 20))) := fun z => h1015 d z x0 x1 x2 x3 x4 x5 x6 x7
  have u73 : (¬ (w 18 = .A)) := fun z => h555 d z x6 u228
  have u34 : (¬ (w 8 = .U)) := fun z => h44 d z u73
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z x0
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1021 d z u34 x0 x1 u235 x6 x7)
  have u120 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h126 d x3 u39 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h362 d z u39 u179
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z u34 u35 u36)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h172 d u10 u33 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h83 d x2 u74 z)
  exact h633 d u110 u120 u132 x1 u235

private theorem h1023 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 3 = .G) → False := by
  intro x0 x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d x0 z)
  have u137 : (Compatible (w 3) (w 4)) := Classical.byContradiction (fun z => h194 d x1 x0 z)
  have u230 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h566 d u80 u87 z)
  exact h665 d u137 u230

private theorem h1024 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 22 = .C) → (¬ (w 23 = .G)) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u19 : (¬ (w 4 = .C)) := fun z => h1023 d z x3
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x1 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x1
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x1 z u242
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x3 z
  have u17 : (¬ (w 4 = .A)) := fun z => h255 d z x0 u153
  have u77 : (¬ (w 19 = .A)) := fun z => h559 d z x0 u229
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u94 : (¬ (w 23 = .U)) := fun z => h964 d z x0 x1 x3
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 x2)
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h584 d x0 u93 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h615 d u93 z u243
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d z u235 x1 x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 x1 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u232 : (¬ (Compatible (w 19) (w 25))) := fun z => h1022 d u20 z u1 u8 u97 u93 x0 x3
  exact h573 d u79 u104 u232

private theorem h1025 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (¬ (w 6 = .C)) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h264 d x0 z u155
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h284 d x0 x3 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h292 d z u29 u162
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x1 z)
  exact h322 d u28 x2 u169

private theorem h1026 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 8 = .A) → False := by
  intro x0 x1
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u159 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h279 d x0 u74 z)
  have u172 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h332 d u30 x1 z)
  exact h711 d u159 u172

private theorem h1028 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 5 = .U)) → (w 0 = .U) → (w 1 = .G) → (w 4 = .G) → (w 20 = .A) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x2 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x4
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h76 d x2 x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h359 d x0 z u179
  have u37 : (¬ (w 9 = .A)) := fun z => h427 d z u74 u196
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 x5 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x4 z u148
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d u37 u38 u39 z)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h442 d u40 x6 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 x1 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h266 d u24 z u155
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h122 d x3 u31 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h294 d z u31 u162
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h337 d u31 u40 z)
  have u130 : (¬ (Compatible (w 2) (w 6))) := fun z => h630 d u108 u119 z u199 u228
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u26 : (¬ (w 6 = .U)) := fun z => h163 d u9 z u130
  have u25 : (¬ (w 6 = .A)) := fun z => h315 d z u74 u168
  exact h7 d u25 u26 u27 u28

private theorem h1031 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (¬ (w 14 = .C)) → (¬ (w 14 = .A)) → (w 9 = .U) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u204 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h462 d x4 x0 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h522 d z x0 u219
  have u194 : (¬ (Compatible (w 9) (w 16))) := fun z => h736 d z u204
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d x2 z x1 u60)
  have u65 : (¬ (w 16 = .A)) := fun z => h420 d x3 z u194
  exact h56 d u58 u65

private theorem h1033 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 15 = .G) → (w 16 = .A) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u45 : (¬ (w 11 = .A)) := fun z => h467 d z x0 u206
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h496 d x0 x2 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x3 x4 z)
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d u213 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  exact h509 d u55 x1 u216

private theorem h1034 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (¬ (w 12 = .U)) → (Compatible (w 15) (w 17)) → (w 14 = .U) → (¬ (w 12 = .C)) → (Compatible (w 9) (w 20)) → (Compatible (w 10) (w 19)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d x0 z)
  have u209 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h482 d x0 x7 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h486 d z u55 u210
  have u211 : (¬ (Compatible (w 12) (w 14))) := fun z => h739 d x5 x6 u209 z x2
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d z x1 x4 u52)
  exact h487 d u49 x3 u211

private theorem h1035 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (¬ (w 11 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .U)) → (¬ (w 12 = .C)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (¬ (w 11 = .C)) → (Compatible (w 10) (w 19)) → (w 17 = .C) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h520 d x0 z u219
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 x3 x2 z)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h530 d u64 x9 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1033 d z u64 u65 x1 x7
  have u48 : (¬ (w 11 = .G)) := fun z => h1034 d z u50 u221 x0 x4 x5 x8 x10
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x1 x7 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h400 d x6 u45 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h483 d z u54 u210
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 u50 x4 z)
  exact h502 d u52 x9 u214

private theorem h1036 {w : Sequence 26} (d : UniqueDesigns w target) : (w 16 = .C) → (¬ (w 15 = .C)) → (¬ (w 15 = .U)) → (w 9 = .U) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u184 : (Compatible (w 8) (w 16)) := Classical.byContradiction (fun z => h382 d x6 x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h526 d z x0 u220
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h670 d x5 x4 u184 z x8 x7
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z x2 x1 u64)
  exact h416 d x3 u61 u193

private theorem h1037 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 14 = .C)) → (¬ (w 15 = .U)) → (¬ (w 12 = .C)) → (¬ (w 14 = .A)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (w 10 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x8
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x8 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x10 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h1031 d z x0 x3 x5 x8
  have u67 : (¬ (w 16 = .C)) := fun z => h1036 d z u63 x1 x5 x6 x9 x10 x11 x12
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d x3 z x0 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d u58 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1035 d u58 z u63 x1 x2 x4 x5 u47 x7 u71 u75)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h476 d u46 u65 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d u46 z)
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h752 d u208 z
  exact h503 d u53 u58 u215

private theorem h1038 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (w 10 = .G) → False := by
  intro x0 x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d x0 z)
  have u203 : (Compatible (w 10) (w 14)) := Classical.byContradiction (fun z => h458 d x1 x0 z)
  have u223 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h538 d u68 u71 z)
  exact h745 d u203 u223

private theorem h1039 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 9 = .U) → (Compatible (w 4) (w 17)) → (w 10 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x3
  have u181 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h370 d x5 x0 z)
  have u202 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h454 d x3 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h470 d z x0 u206
  have u189 : (¬ (Compatible (w 9) (w 11))) := fun z => h668 d x4 x2 u181 z x7 x6
  have u191 : (¬ (Compatible (w 9) (w 13))) := fun z => h730 d z u202
  have u45 : (¬ (w 11 = .A)) := fun z => h400 d x1 z u189
  have u53 : (¬ (w 13 = .A)) := fun z => h408 d x1 z u191
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d u45 z u47 u48)
  exact h52 d u46 u53

private theorem h1040 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .U)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (w 10 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u51 : (¬ (w 12 = .C)) := fun z => h1039 d z x2 x3 x5 x6 x7 x8 x9
  have u59 : (¬ (w 14 = .C)) := fun z => h1038 d z x5
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x5 z)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h1037 d u59 x0 u51 z x1 x2 x3 x4 x5 x6 x7 x8 x9)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h412 d x2 u57 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h523 d z u66 u220
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d u192 z
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x6 x3 z u192 x9 x8
  have u64 : (¬ (w 15 = .G)) := fun z => h530 d z u71 u221
  have u63 : (¬ (w 15 = .C)) := fun z => h378 d x7 z u183
  exact h16 d u61 x0 u63 u64

private theorem h1041 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 16 = .C) → (w 15 = .U) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h468 d x0 z u206
  have u50 : (¬ (w 12 = .U)) := fun z => h484 d z u53 u210
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h507 d u53 x2 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 u50 x3 z)
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  exact h498 d u52 x1 u213

private theorem h1043 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (w 14 = .G) → (¬ (w 14 = .U)) → (¬ (w 12 = .C)) → (w 9 = .U) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  have u59 : (¬ (w 14 = .C)) := fun z => h1038 d z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x6
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x6 z)
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h987 d z x4 x3 u47 x0 x1 u59)
  have u215 : (¬ (Compatible (w 13) (w 14))) := fun z => h756 d u213 z
  have u55 : (¬ (w 13 = .C)) := fun z => h505 d z x2 u215
  have u48 : (¬ (w 11 = .G)) := fun z => h54 d z u55
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x1 u47 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h400 d x5 u45 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h483 d z u54 u210
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 x0 x4 z)
  exact h502 d u52 u71 u214

private theorem h1044 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (w 10 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u59 : (¬ (w 14 = .C)) := fun z => h1038 d z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z x3
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h436 d x0 x8 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1039 d z x0 x1 x3 x4 x5 x6 x7
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h1040 d z u198 x0 x1 x2 x3 x4 x5 x6 x7)
  have u57 : (¬ (w 14 = .A)) := fun z => h519 d z u62 u219
  have u65 : (¬ (w 16 = .A)) := fun z => h524 d u62 z u220
  have u58 : (¬ (w 14 = .U)) := fun z => h56 d z u65
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 u58 u59 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d u60 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1041 d z u67 u62 u51
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1043 d z u46 u60 u58 u51 x0 x3)
  have u45 : (¬ (w 11 = .A)) := fun z => h467 d z u50 u206
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h478 d u48 u67 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h505 d u55 u60 z)
  exact h752 d u208 u215

private theorem h1045 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (w 9 = .A) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 8 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  have u57 : (¬ (w 14 = .A)) := fun z => h519 d z x0 u219
  exact h1002 d x0 u57 x2 x3 x4 x5 x1 x7 x6

private theorem h1046 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (Compatible (w 8) (w 13)) → (Compatible (w 9) (w 12)) → (w 15 = .G) → (w 14 = .A) → (w 9 = .A) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x4 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h263 d x0 z u155
  have u158 : (Compatible (w 5) (w 16)) := Classical.byContradiction (fun z => h275 d x0 u66 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h291 d z u30 u162
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h336 d u30 x5 z)
  have u175 : (Compatible (w 7) (w 14)) := Classical.byContradiction (fun z => h344 d u30 x4 z)
  have u167 : (¬ (Compatible (w 6) (w 15))) := fun z => h708 d u158 z u175 x1 x2
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u27 : (¬ (w 6 = .C)) := fun z => h313 d z x3 u167
  have u28 : (¬ (w 6 = .G)) := fun z => h318 d z x6 u168
  exact h7 d u25 u26 u27 u28

private theorem h1047 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (¬ (w 8 = .A)) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → (w 20 = .A) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  have u19 : (¬ (w 4 = .C)) := fun z => h1023 d z x6
  have u18 : (¬ (w 4 = .U)) := fun z => h256 d z x5 u153
  have u78 : (¬ (w 19 = .U)) := fun z => h560 d z x5 u229
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z u20
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z u20
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z x0 x1
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z x0 x1
  have u34 : (¬ (w 8 = .U)) := fun z => h1014 d z x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x2 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h1008 d z u36 u75
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z u36
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h206 d x6 u75 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d u41 u42 u43 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d u44 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h466 d u44 u79 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h998 d z u44
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h254 d u20 u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1038 d z u44
  have u38 : (¬ (w 9 = .U)) := fun z => h1044 d z u152 u205 u44 u140 u36 x3 x4 x5
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x1 x0)
  have u46 : (¬ (w 11 = .U)) := fun z => h991 d z u152 u71 u140 u36 u37 x4 x3
  have u51 : (¬ (w 12 = .C)) := fun z => h994 d z u47 u46 u44 u37
  have u62 : (¬ (w 15 = .U)) := fun z => h1045 d z u37 u59 u152 u140 u36 x3 x4
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h1003 d u62 z x3 x4 u51 u47 u59 u152 u71 u140 u36 u37)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u194 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h419 d u37 u66 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h523 d z u66 u220
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h736 d u194 z
  have u63 : (¬ (w 15 = .C)) := fun z => h462 d u44 z u204
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 u62 u63 z)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h530 d u64 u71 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d u37 z u192
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h992 d z u51 u57 u47 u63 u59 u62 u58 u46)
  have u190 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h403 d u37 u50 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h467 d z u50 u206
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u182 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h374 d u36 u55 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1046 d z u182 u190 u64 u57 u37 u75
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h268 d u22 u37 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1025 d u22 z u79 x5)
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  exact h297 d u27 u36 u163

private theorem h1048 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u75 : (¬ (w 18 = .C)) := fun z => h430 d x0 z u196
  have u197 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h434 d x0 x3 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h46 d z u75
  have u185 : (¬ (Compatible (w 8) (w 20))) := fun z => h722 d z u197
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x1 z x2 u36)
  exact h384 d u34 x4 u185

private theorem h1049 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (w 0 = .U) → (w 1 = .G) → (Compatible (w 20) (w 23)) → (Compatible (w 19) (w 25)) → (w 20 = .A) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1023 d z x6
  have u18 : (¬ (w 4 = .U)) := fun z => h256 d z x5 u153
  have u78 : (¬ (w 19 = .U)) := fun z => h560 d z x5 u229
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z u20
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1048 d z x0 u35 u79 x5
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1047 d u40 z x0 x3 x4 x5 x6)
  have u120 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h126 d x2 u39 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h362 d z u39 u179
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x0 z u35 u36)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h171 d u9 u34 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h84 d x1 u73 z)
  exact h633 d u110 u120 u132 x4 x3

private theorem h1050 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 20) (w 23)) → (w 22 = .C) → (¬ (w 23 = .G)) → (w 3 = .G) → False := by
  intro x0 x1 x2 x3
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1023 d z x3
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x3 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x3 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h1024 d z x1 x2 x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u18 : (¬ (w 4 = .U)) := fun z => h256 d z u81 u153
  have u78 : (¬ (w 19 = .U)) := fun z => h560 d z u81 u229
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h573 d u79 u104 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x1
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x1 z u242
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x3 z
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d z x0 x1 x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 x1 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z u81 u133
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  have u93 : (¬ (w 23 = .A)) := fun z => h96 d u2 z u113
  have u97 : (¬ (w 24 = .A)) := fun z => h100 d u2 z u114
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 x2)
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z u99 u100)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1049 d z u2 u8 x0 u232 u81 x3)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h359 d u33 z u179
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h391 d u33 u94 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1028 d u33 z u2 u8 u20 u81 u87)
  have u37 : (¬ (w 9 = .A)) := fun z => h427 d z u74 u196
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 u81 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1025 d u22 z u79 u81)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h355 d u29 u98 z)
  have u138 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h198 d x3 u27 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d u20 z u148
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h666 d u138 u178 u187 z u228
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d u37 u38 u39 z)
  exact h442 d u40 u87 u199

private theorem h1051 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x1
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h210 d x0 z u141
  have u103 : (¬ (w 25 = .C)) := fun z => h222 d x0 z u144
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h578 d z u87 u233
  have u96 : (¬ (w 23 = .G)) := fun z => h601 d u87 z u239
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h962 d z u92 u96 x0 u237)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z u91
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u82 : (¬ (w 20 = .U)) := fun z => h1024 d z u91 u96 x0
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1050 d z u91 u96 x0
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d u81 z u235
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u7 : (¬ (w 1 = .C)) := fun z => h949 d z u93 u81 u91 x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 u91 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z u81 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1052 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .A) → (w 2 = .U) → (w 1 = .G) → (¬ (w 22 = .C)) → (¬ (w 22 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h608 d z x0 u241
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h184 d x1 x0 z)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d x4 u90 x3 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  exact h154 d x2 u103 u127

private theorem h1053 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (¬ (w 22 = .C)) → (w 3 = .C) → (¬ (w 22 = .A)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u142 : (Compatible (w 3) (w 23)) := Classical.byContradiction (fun z => h213 d x2 x0 z)
  have u103 : (¬ (w 25 = .C)) := fun z => h622 d x0 z u244
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h672 d u142 z
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u90 : (¬ (w 22 = .U)) := fun z => h579 d x4 z u234
  exact h23 d x3 u90 x1 u92

private theorem h1054 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 23 = .A) → (¬ (w 22 = .C)) → (w 3 = .C) → (¬ (w 22 = .A)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h608 d z x1 u241
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d x4 u90 x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d u92 z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x3 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d x0 x3 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h1052 d x1 z x0 x2 x4
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  have u2 : (¬ (w 0 = .U)) := fun z => h88 d z x5 u111
  exact h1 d u1 u2 u3 u4

private theorem h1055 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u14 : (¬ (w 3 = .U)) := fun z => h208 d z x0 u141
  have u86 : (¬ (w 21 = .U)) := fun z => h575 d x0 z u233
  have u102 : (¬ (w 25 = .U)) := fun z => h591 d x0 z u237
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d x0 z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u104 : (¬ (w 25 = .G)) := fun z => h221 d u15 z u144
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d u15 z
  have u95 : (¬ (w 23 = .C)) := fun z => h602 d u88 z u239
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u96 : (¬ (w 23 = .G)) := fun z => h1053 d z u91 u15 u89 x0
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u90 : (¬ (w 22 = .U)) := fun z => h608 d z u93 u241
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d u92 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1054 d z u93 u91 u15 u89 x0
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 u92 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z x0 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1056 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (¬ (Compatible (w 20) (w 22))) → (¬ (w 20 = .U)) → (¬ (w 20 = .A)) → (¬ (Compatible (w 20) (w 25))) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x0 x1
  have u84 : (¬ (w 20 = .G)) := fun z => h594 d z u103 x4
  exact h21 d x3 x2 u83 u84

private theorem h1057 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .A) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1055 d z x1 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x2
  have u82 : (¬ (w 20 = .U)) := fun z => h584 d z x0 x1
  have u86 : (¬ (w 21 = .U)) := fun z => h600 d z x0 u239
  have u90 : (¬ (w 22 = .U)) := fun z => h608 d z x0 u241
  have u102 : (¬ (w 25 = .U)) := fun z => h619 d x0 z u244
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z u82 u81
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u142 : (Compatible (w 3) (w 23)) := Classical.byContradiction (fun z => h212 d u14 x0 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h672 d u142 z
  have u92 : (¬ (w 22 = .G)) := fun z => h1056 d z u234 u82 u81 u237
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d u89 u90 z u92)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h582 d z u91 u234
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  exact h21 d u81 u82 u83 u84

private theorem h1058 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 23 = .A)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x2
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h609 d x0 z u241
  have u100 : (¬ (w 24 = .G)) := fun z => h613 d x0 z u242
  have u15 : (¬ (w 3 = .C)) := fun z => h221 d z u104 u144
  have u83 : (¬ (w 20 = .C)) := fun z => h593 d z u104 u237
  have u95 : (¬ (w 23 = .C)) := fun z => h621 d z u104 u244
  have u99 : (¬ (w 24 = .C)) := fun z => h625 d z u104 u245
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d x1 z u95 u96)
  have u85 : (¬ (w 21 = .A)) := fun z => h599 d z u94 u239
  have u97 : (¬ (w 24 = .A)) := fun z => h616 d u94 z u243
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z u99 u100)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h215 d u13 u98 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z u83)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  exact h582 d u84 x0 u234

private theorem h1062 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (¬ (w 22 = .U)) → (w 20 = .G) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d x2 z u237
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u15 : (¬ (w 3 = .C)) := fun z => h209 d z x2 u141
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z x0 u105
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d x0 z u116
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h932 d u15 z u3 u92 x1 x3 u16 u144)
  exact h30 d u4 u11

private theorem h1063 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 1 = .G)) → (w 24 = .G) → (w 25 = .U) → (w 21 = .A) → (¬ (w 3 = .C)) → (¬ (w 20 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d x0 z u105
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x0 x6 x5 z)
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h189 d u11 x2 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z x4 u123
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z x3 u127
  exact h2 d u5 u6 u7 x1

private theorem h1065 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .U)) → (w 20 = .G) → (¬ (w 20 = .C)) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d x1 z u237
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u15 : (¬ (w 3 = .C)) := fun z => h209 d z x1 u141
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x3 x4
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x4
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x0 u91 u92)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h907 d x1 x0 z u91 x3 u237)
  have u8 : (¬ (w 1 = .G)) := fun z => h1062 d z x0 x1 u91 x4
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h611 d u89 z u242
  have u99 : (¬ (w 24 = .C)) := fun z => h618 d u96 z u243
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u97 : (¬ (w 24 = .A)) := fun z => h623 d z u102 u245
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h1063 d z u8 u100 u102 u85 u15 x2
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h932 d u15 u4 z u92 x0 u91 u16 u144)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 x1 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d u3 u96 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z u14 u117
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  exact h2 d u5 u6 u7 u8

private theorem h1066 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 1 = .G)) → (w 23 = .G) → (w 22 = .U) → (w 20 = .G) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h209 d z x4 u141
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d x0 x4 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d x0 x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z u12 u116
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  exact h887 d x3 u117 u124 u7 x1 u16 u15 u144

private theorem h1067 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .G)) → (w 23 = .G) → (w 22 = .U) → (¬ (w 23 = .C)) → (w 20 = .G) → (¬ (w 20 = .C)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h209 d z x4 u141
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x7
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x7
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d x2 z
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x7
  have u103 : (¬ (w 25 = .C)) := fun z => h594 d x4 z u237
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u3 : (¬ (w 0 = .C)) := fun z => h1066 d z x0 x1 x2 x4 x7
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h883 d z u3 u92 u16 x3 u15 u2 x6 u144
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 u3 z)
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h853 d u4 x3 x6 z u115)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 x5 u15 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  exact h842 d u13 u123 u92 u7 x0 x6 u127 u144

private theorem h1068 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (¬ (w 20 = .C)) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x2 x3
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u15 : (¬ (w 3 = .C)) := fun z => h209 d z x0 u141
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d x0 z x2
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h1065 d z x0 x1 x2 x3)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h24 d u93 u94 u95 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h1067 d z u96 u90 u95 x0 x1 u91 x3)
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z u8 u105
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d u8 z u116
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 u3 z)
  exact h30 d u4 u11

private theorem h1069 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (¬ (w 0 = .G)) → (¬ (w 23 = .C)) → (w 25 = .C) → (w 3 = .C) → (w 20 = .U) → (¬ (w 20 = .G)) → (¬ (w 20 = .C)) → (¬ (Compatible (w 20) (w 23))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u96 : (¬ (w 23 = .G)) := fun z => h622 d z x3 u244
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x4 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d x0 x4 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h154 d x0 x3 z)
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u1 : (¬ (w 0 = .A)) := fun z => h87 d z x5 u111
  have u2 : (¬ (w 0 = .U)) := fun z => h876 d z u111 x6 u135 x2 x7 u96 x8
  exact h1 d u1 u2 u3 x1

private theorem h1070 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (¬ (Compatible (w 20) (w 22))) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x2 x3
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1055 d z x2 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u84 : (¬ (w 20 = .G)) := fun z => h1068 d z x0 x2 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x0 u84)
  have u85 : (¬ (w 21 = .A)) := fun z => h576 d u82 z u233
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z u237
  have u89 : (¬ (w 22 = .A)) := fun z => h580 d u82 z x1
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d u15 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h610 d u92 z u241
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d u92 z
  have u96 : (¬ (w 23 = .G)) := fun z => h622 d z u103 u244
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  have u8 : (¬ (w 1 = .G)) := fun z => h1069 d z u4 u95 u103 u15 u82 u84 x0 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 u92 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z u94 u113
  have u9 : (¬ (w 2 = .A)) := fun z => h175 d z u82 u133
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  exact h28 d u2 u9

private theorem h1071 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → (¬ (w 1 = .G)) → (¬ (w 22 = .G)) → (w 20 = .C) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d x4 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x6
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x6
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h932 d u15 x1 x0 x3 z x5 u16 u144)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h823 d x5 u16 x3 x1 u15 x0 z u144)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d x1 x2 z x0)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h650 d u115 z
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h653 d u115 z
  have u100 : (¬ (w 24 = .G)) := fun z => h149 d u7 z u126
  exact h905 d u90 u100 x4 u2 u136 u144

private theorem h1072 {w : Sequence 26} (d : UniqueDesigns w target) : (w 25 = .A) → (¬ (Compatible (w 1) (w 21))) → (w 2 = .G) → (¬ (w 1 = .G)) → (¬ (w 3 = .C)) → (¬ (w 23 = .G)) → (¬ (w 22 = .G)) → (¬ (w 23 = .A)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z x2 u116
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z x7 x8
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x8
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x8
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z x0 u144
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z x0 u244
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x4 u16)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d x7 u94 z x5)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h842 d u13 x1 x6 u7 x3 u91 z u144)
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h186 d x2 u95 z)
  exact h663 d u127 u135

private theorem h1073 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (¬ (w 1 = .G)) → (¬ (Compatible (w 20) (w 22))) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1070 d z x2 x3 x4)
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d u83 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z x3
  have u92 : (¬ (w 22 = .G)) := fun z => h581 d u83 z x2
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x3 x4
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x4
  have u81 : (¬ (w 20 = .A)) := fun z => h1055 d z x3 x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u7 : (¬ (w 1 = .C)) := fun z => h109 d z x0 u116
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d x0 u83 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u101 : (¬ (w 25 = .A)) := fun z => h1072 d z u123 x0 x1 u15 u96 u92 u93 x4
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h847 d u89 u96 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h580 d z u89 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h186 d x0 u95 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d u82 u81 u13 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z u102 u127
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 u123
  exact h2 d u5 u6 u7 x1

private theorem h1074 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .G)) → (¬ (Compatible (w 20) (w 22))) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1070 d z x1 x2 x3)
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d u83 z u233
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z x2
  have u92 : (¬ (w 22 = .G)) := fun z => h581 d u83 z x1
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x2 x3
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u12 : (¬ (w 2 = .G)) := fun z => h1073 d z x0 x1 x2 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1071 d u3 z x0 u92 u83 u91 x3)
  have u7 : (¬ (w 1 = .C)) := fun z => h66 d u4 z u105
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d u4 u83 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h906 d u4 z u96 u83 u91 u144)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h887 d u90 u117 z u7 x0 u16 u15 u144)
  have u94 : (¬ (w 23 = .U)) := fun z => h620 d z u101 u244
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  exact h98 d u4 u95 u113

private theorem h1075 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 20) (w 22))) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1070 d z x0 x1 x2)
  have u88 : (¬ (w 21 = .G)) := fun z => h577 d u83 z u233
  have u92 : (¬ (w 22 = .G)) := fun z => h581 d u83 z x0
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d z u88
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h1074 d z x0 x1 x2)
  have u3 : (¬ (w 0 = .C)) := fun z => h65 d z u8 u105
  have u11 : (¬ (w 2 = .C)) := fun z => h110 d u8 z u116
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h932 d u15 u4 u3 u92 z u91 u16 u144)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h823 d u91 u16 u92 u4 u15 u3 z u144)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h649 d u115 z
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h883 d u115 u3 u92 u16 z u15 u2 u91 u144)
  exact h146 d u8 u95 u125

private theorem h1078 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  exact h65 d x0 x1 u105

private theorem h1079 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 0) (w 1))) := fun z => h627 d z
  exact h66 d x0 x1 u105

private theorem h1082 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  exact h109 d x0 x1 u116

private theorem h1083 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u116 : (¬ (Compatible (w 1) (w 2))) := fun z => h654 d z
  exact h110 d x0 x1 u116

private theorem h1084 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 20 = .U) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  exact h207 d x0 x1 u141

private theorem h1085 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  exact h208 d x0 x1 u141

private theorem h1086 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  exact h209 d x0 x1 u141

private theorem h1087 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 3) (w 20))) := fun z => h671 d z
  exact h210 d x0 x1 u141

private theorem h1088 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 20 = .U) → False := by
  intro x0 x1
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  exact h255 d x0 x1 u153

private theorem h1089 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  exact h256 d x0 x1 u153

private theorem h1090 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  exact h257 d x0 x1 u153

private theorem h1091 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u153 : (¬ (Compatible (w 4) (w 20))) := fun z => h702 d z
  exact h258 d x0 x1 u153

private theorem h1092 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  exact h263 d x0 x1 u155

private theorem h1093 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  exact h264 d x0 x1 u155

private theorem h1094 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  exact h265 d x0 x1 u155

private theorem h1095 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u155 : (¬ (Compatible (w 5) (w 6))) := fun z => h703 d z
  exact h266 d x0 x1 u155

private theorem h1096 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (w 7 = .U) → False := by
  intro x0 x1
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  exact h291 d x0 x1 u162

private theorem h1097 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (w 7 = .A) → False := by
  intro x0 x1
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  exact h292 d x0 x1 u162

private theorem h1098 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 7 = .G) → False := by
  intro x0 x1
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  exact h293 d x0 x1 u162

private theorem h1099 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 7 = .C) → False := by
  intro x0 x1
  have u162 : (¬ (Compatible (w 6) (w 7))) := fun z => h715 d z
  exact h294 d x0 x1 u162

private theorem h1100 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 9 = .U) → False := by
  intro x0 x1
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  exact h359 d x0 x1 u179

private theorem h1101 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 9 = .A) → False := by
  intro x0 x1
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  exact h360 d x0 x1 u179

private theorem h1102 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 9 = .G) → False := by
  intro x0 x1
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  exact h361 d x0 x1 u179

private theorem h1103 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 9 = .C) → False := by
  intro x0 x1
  have u179 : (¬ (Compatible (w 8) (w 9))) := fun z => h720 d z
  exact h362 d x0 x1 u179

private theorem h1106 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 10 = .G) → False := by
  intro x0 x1
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  exact h397 d x0 x1 u188

private theorem h1107 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u188 : (¬ (Compatible (w 9) (w 10))) := fun z => h724 d z
  exact h398 d x0 x1 u188

private theorem h1110 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 17 = .G) → False := by
  intro x0 x1
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  exact h425 d x0 x1 u195

private theorem h1111 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 17 = .C) → False := by
  intro x0 x1
  have u195 : (¬ (Compatible (w 9) (w 17))) := fun z => h737 d z
  exact h426 d x0 x1 u195

private theorem h1112 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .A) → (w 18 = .U) → False := by
  intro x0 x1
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  exact h427 d x0 x1 u196

private theorem h1113 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (w 18 = .A) → False := by
  intro x0 x1
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  exact h428 d x0 x1 u196

private theorem h1114 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 18 = .G) → False := by
  intro x0 x1
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  exact h429 d x0 x1 u196

private theorem h1115 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 18 = .C) → False := by
  intro x0 x1
  have u196 : (¬ (Compatible (w 9) (w 18))) := fun z => h738 d z
  exact h430 d x0 x1 u196

private theorem h1116 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (w 12 = .U) → False := by
  intro x0 x1
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  exact h467 d x0 x1 u206

private theorem h1117 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 12 = .A) → False := by
  intro x0 x1
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  exact h468 d x0 x1 u206

private theorem h1118 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (w 12 = .G) → False := by
  intro x0 x1
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  exact h469 d x0 x1 u206

private theorem h1119 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 12 = .C) → False := by
  intro x0 x1
  have u206 : (¬ (Compatible (w 11) (w 12))) := fun z => h747 d z
  exact h470 d x0 x1 u206

private theorem h1120 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 13 = .U) → False := by
  intro x0 x1
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  exact h483 d x0 x1 u210

private theorem h1121 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 13 = .A) → False := by
  intro x0 x1
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  exact h484 d x0 x1 u210

private theorem h1122 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .C) → (w 13 = .G) → False := by
  intro x0 x1
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  exact h485 d x0 x1 u210

private theorem h1123 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 13 = .C) → False := by
  intro x0 x1
  have u210 : (¬ (Compatible (w 12) (w 13))) := fun z => h754 d z
  exact h486 d x0 x1 u210

private theorem h1124 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (w 15 = .U) → False := by
  intro x0 x1
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  exact h519 d x0 x1 u219

private theorem h1125 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (w 15 = .A) → False := by
  intro x0 x1
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  exact h520 d x0 x1 u219

private theorem h1126 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (w 15 = .G) → False := by
  intro x0 x1
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  exact h521 d x0 x1 u219

private theorem h1127 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (w 15 = .C) → False := by
  intro x0 x1
  have u219 : (¬ (Compatible (w 14) (w 15))) := fun z => h758 d z
  exact h522 d x0 x1 u219

private theorem h1128 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (w 16 = .U) → False := by
  intro x0 x1
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  exact h523 d x0 x1 u220

private theorem h1129 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (w 16 = .A) → False := by
  intro x0 x1
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  exact h524 d x0 x1 u220

private theorem h1130 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (w 16 = .G) → False := by
  intro x0 x1
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  exact h525 d x0 x1 u220

private theorem h1131 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (w 16 = .C) → False := by
  intro x0 x1
  have u220 : (¬ (Compatible (w 15) (w 16))) := fun z => h759 d z
  exact h526 d x0 x1 u220

private theorem h1132 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .A) → (w 20 = .U) → False := by
  intro x0 x1
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  exact h559 d x0 x1 u229

private theorem h1133 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  exact h560 d x0 x1 u229

private theorem h1134 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  exact h561 d x0 x1 u229

private theorem h1135 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u229 : (¬ (Compatible (w 19) (w 20))) := fun z => h760 d z
  exact h562 d x0 x1 u229

private theorem h1136 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 21 = .U) → False := by
  intro x0 x1
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  exact h575 d x0 x1 u233

private theorem h1137 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 21 = .A) → False := by
  intro x0 x1
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  exact h576 d x0 x1 u233

private theorem h1138 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 21 = .G) → False := by
  intro x0 x1
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  exact h577 d x0 x1 u233

private theorem h1139 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 21 = .C) → False := by
  intro x0 x1
  have u233 : (¬ (Compatible (w 20) (w 21))) := fun z => h761 d z
  exact h578 d x0 x1 u233

private theorem h1141 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 23 = .A) → False := by
  intro x0 x1
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  exact h608 d x0 x1 u241

private theorem h1142 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 23 = .G) → False := by
  intro x0 x1
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  exact h609 d x0 x1 u241

private theorem h1143 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 23 = .C) → False := by
  intro x0 x1
  have u241 : (¬ (Compatible (w 22) (w 23))) := fun z => h768 d z
  exact h610 d x0 x1 u241

private theorem h1144 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (w 24 = .U) → False := by
  intro x0 x1
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  exact h611 d x0 x1 u242

private theorem h1145 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 24 = .A) → False := by
  intro x0 x1
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  exact h612 d x0 x1 u242

private theorem h1146 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 24 = .G) → False := by
  intro x0 x1
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  exact h613 d x0 x1 u242

private theorem h1147 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (w 24 = .C) → False := by
  intro x0 x1
  have u242 : (¬ (Compatible (w 22) (w 24))) := fun z => h769 d z
  exact h614 d x0 x1 u242

private theorem h1148 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .A) → (w 24 = .U) → False := by
  intro x0 x1
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  exact h615 d x0 x1 u243

private theorem h1149 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (w 24 = .A) → False := by
  intro x0 x1
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  exact h616 d x0 x1 u243

private theorem h1150 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (w 24 = .G) → False := by
  intro x0 x1
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  exact h617 d x0 x1 u243

private theorem h1151 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (w 24 = .C) → False := by
  intro x0 x1
  have u243 : (¬ (Compatible (w 23) (w 24))) := fun z => h770 d z
  exact h618 d x0 x1 u243

private theorem h1153 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (w 25 = .A) → False := by
  intro x0 x1
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  exact h620 d x0 x1 u244

private theorem h1154 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (w 25 = .G) → False := by
  intro x0 x1
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  exact h621 d x0 x1 u244

private theorem h1155 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (w 25 = .C) → False := by
  intro x0 x1
  have u244 : (¬ (Compatible (w 23) (w 25))) := fun z => h771 d z
  exact h622 d x0 x1 u244

private theorem h1156 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .A) → (w 25 = .U) → False := by
  intro x0 x1
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  exact h623 d x0 x1 u245

private theorem h1157 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .U) → (w 25 = .A) → False := by
  intro x0 x1
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  exact h624 d x0 x1 u245

private theorem h1158 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .C) → (w 25 = .G) → False := by
  intro x0 x1
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  exact h625 d x0 x1 u245

private theorem h1159 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .G) → (w 25 = .C) → False := by
  intro x0 x1
  have u245 : (¬ (Compatible (w 24) (w 25))) := fun z => h772 d z
  exact h626 d x0 x1 u245

private theorem h1160 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .G)) → (w 1 = .G) → (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (¬ (w 2 = .C)) := fun z => h1083 d x1 z
  have u4 : (¬ (w 0 = .G)) := fun z => h30 d z u11
  have u3 : (¬ (w 0 = .C)) := fun z => h1078 d z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h932 d x2 u4 u3 x0 z x3 u16 u144)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h823 d x3 u16 x0 u4 x2 u3 z u144)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u125 : (¬ (Compatible (w 1) (w 23))) := fun z => h649 d u115 z
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h883 d u115 u3 x0 u16 z x2 u2 x3 u144)
  exact h146 d x1 u95 u125

private theorem h1161 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (¬ (w 3 = .C)) → (¬ (Compatible (w 3) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x3
  have u85 : (¬ (w 21 = .A)) := fun z => h599 d z x0 u239
  have u13 : (¬ (w 3 = .A)) := fun z => h211 d z x0 x2
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  exact h4 d u13 u14 x1 u16

private theorem h1162 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (¬ (w 23 = .U)) → (¬ (w 23 = .A)) → False := by
  intro x0 x1 x2
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x0 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d x0 z
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  exact h24 d x2 x1 u95 u96

private theorem h1163 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1055 d z x2 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u84 : (¬ (w 20 = .G)) := fun z => h1068 d z x0 x2 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z x0 u84)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z x1 u16)
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  exact h32 d u14 u85

private theorem h1164 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (w 3 = .C)) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h1075 d z x2 x3)
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h672 d z u234
  have u94 : (¬ (w 23 = .U)) := fun z => h1161 d z x1 u142 x3
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x2 x3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1163 d z x1 x2 x3)
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z x2
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x3
  have u92 : (¬ (w 22 = .G)) := fun z => h1162 d z u94 u93
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d u92 z x1 u91 x3
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h678 d z u234
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h220 d x0 z u144
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d x0 z u143
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u4 : (¬ (w 0 = .G)) := fun z => h906 d z u90 u96 u83 u91 u144
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h1144 d u89 z
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1071 d z u4 u8 u92 u83 u91 x3)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 u99 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 u83 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z u102 u127
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 u123
  exact h2 d u5 u6 u7 u8

private theorem h1165 {w : Sequence 26} (d : UniqueDesigns w target) : (w 2 = .G) → (w 25 = .A) → (¬ (w 23 = .G)) → (w 20 = .C) → (¬ (w 22 = .G)) → (¬ (w 3 = .C)) → (¬ (w 23 = .A)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z x6 x7
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x4 z x5 u91 x7
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d x0 x3 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h1072 d x1 z x0 u8 x5 x2 x4 x6 x7)
  exact h657 d u123 u133

private theorem h1166 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h1075 d z x1 x2)
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h672 d z u234
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u94 : (¬ (w 23 = .U)) := fun z => h1161 d z x0 u142 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1162 d z u94 u93
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d u92 z x0 u91 x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1163 d z x0 x1 x2)
  have u96 : (¬ (w 23 = .G)) := fun z => h585 d u83 z x1
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u14 : (¬ (w 3 = .U)) := fun z => h1164 d z x0 x1 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 x0 u16)
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d u13 z u144
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h905 d u90 u100 u83 u2 z u144)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u12 : (¬ (w 2 = .G)) := fun z => h1165 d z u101 u96 u83 u92 x0 u93 x2
  have u3 : (¬ (w 0 = .C)) := fun z => h29 d z u12
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1071 d u3 z u8 u92 u83 u91 x2)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d u4 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d u4 u95 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h846 d z u92 u91 u7 u8 u127)
  exact h640 d u113 u124

private theorem h1167 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 20) (w 23))) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x1
  have u81 : (¬ (w 20 = .A)) := fun z => h1055 d z x0 x1
  have u93 : (¬ (w 23 = .A)) := fun z => h1057 d z x0 x1
  have u91 : (¬ (w 22 = .C)) := fun z => h1058 d z u93 x1
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h1075 d z x0 x1)
  have u142 : (¬ (Compatible (w 3) (w 23))) := fun z => h672 d z u234
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1166 d z x0 x1)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h1086 d u15 z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d u15 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h917 d u15 z u81)
  have u96 : (¬ (w 23 = .G)) := fun z => h213 d u15 z u142
  have u83 : (¬ (w 20 = .C)) := fun z => h1138 d z u88
  have u95 : (¬ (w 23 = .C)) := fun z => h602 d u88 z u239
  have u101 : (¬ (w 25 = .A)) := fun z => h592 d u82 z u237
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 u95
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d u92 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1069 d z u4 u95 u103 u15 u82 u84 u83 x0
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 u92 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z u94 u113
  have u9 : (¬ (w 2 = .A)) := fun z => h175 d z u82 u133
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  exact h28 d u2 u9

private theorem h1168 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (Compatible (w 1) (w 9)) → (Compatible (w 19) (w 25)) → (w 0 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x3 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h171 d u9 x0 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h84 d x3 u73 z)
  exact h633 d u110 x1 u132 x2 x4

private theorem h1169 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 3 = .C) → False := by
  intro x0 x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x1 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x0 z)
  have u137 : (Compatible (w 3) (w 4)) := Classical.byContradiction (fun z => h193 d x1 x0 z)
  have u230 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h565 d u79 u88 z)
  exact h665 d u137 u230

private theorem h1171 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h1100 d x0 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1112 d z u74
  exact h10 d u37 u38 x2 x1

private theorem h1174 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 18 = .G) → (w 9 = .A) → (¬ (w 5 = .U)) → False := by
  intro x0 x1 x2 x3
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x0
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x0 z
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h317 d x0 x1 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x3 u23 u24)
  have u30 : (¬ (w 7 = .U)) := fun z => h336 d z x2 u173
  exact h39 d u21 u30

private theorem h1175 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (¬ (w 6 = .C)) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d x0 z
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h352 d u30 x3 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x1 z)
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  exact h229 d x2 u28 u146

private theorem h1176 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .U) → (w 18 = .G) → (w 9 = .A) → (¬ (w 5 = .U)) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u27 : (¬ (w 6 = .C)) := fun z => h1174 d z x1 x2 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h1175 d z u27 x4 x5
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h352 d x0 x5 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h336 d x0 x2 z)
  have u145 : (¬ (Compatible (w 4) (w 5))) := fun z => h691 d z u177
  have u159 : (¬ (Compatible (w 5) (w 18))) := fun z => h712 d z u173
  have u24 : (¬ (w 5 = .G)) := fun z => h225 d x4 z u145
  have u23 : (¬ (w 5 = .C)) := fun z => h281 d z x1 u159
  exact h6 d u21 x3 u23 u24

private theorem h1177 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 8 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d x0 z)
  have u159 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h281 d x0 u76 z)
  have u172 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h334 d u32 x1 z)
  exact h711 d u159 u172

private theorem h1178 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 4 = .C) → False := by
  intro x0 x1
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d x0 z)
  have u145 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h225 d x1 x0 z)
  have u176 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h349 d u31 u80 z)
  exact h690 d u145 u176

private theorem h1179 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 4 = .C) → False := by
  intro x0 x1
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d x1 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x0 z)
  have u147 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h233 d x1 x0 z)
  have u227 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h553 d u75 u80 z)
  exact h696 d u147 u227

private theorem h1180 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (¬ (w 9 = .C)) → (Compatible (w 19) (w 25)) → (w 0 = .U) → (w 1 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d x0 z x1)
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h1168 d x0 z x2 x3 x5
  exact h125 d x4 u40 u120

private theorem h1181 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 9 = .C)) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1171 d x0 z x1)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 x3 z)
  have u148 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h237 d x2 u40 z)
  exact h699 d u148 u228

private theorem h1182 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (w 17 = .G) → (Compatible (w 4) (w 17)) → (¬ (w 15 = .U)) → (w 9 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h412 d x4 x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h1128 d z u66
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d u192 z
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x5 x2 z u192 x7 x8
  have u63 : (¬ (w 15 = .C)) := fun z => h529 d z x1 u221
  have u64 : (¬ (w 15 = .G)) := fun z => h377 d x6 z u183
  exact h16 d u61 x3 u63 u64

private theorem h1183 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (¬ (w 14 = .A)) → (w 10 = .C) → (¬ (w 14 = .C)) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u58 : (¬ (w 14 = .U)) := fun z => h1125 d z x0
  have u193 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h416 d x4 x0 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d x1 u58 x3 z)
  have u203 : (¬ (Compatible (w 10) (w 14))) := fun z => h733 d u193 z
  exact h457 d x2 u60 u203

private theorem h1184 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (¬ (w 14 = .A)) → (w 10 = .C) → (¬ (w 14 = .C)) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u67 : (¬ (w 16 = .C)) := fun z => h1131 d x0 z
  have u204 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h461 d x2 x0 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u194 : (¬ (Compatible (w 9) (w 16))) := fun z => h736 d z u204
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d x1 z x3 u60)
  have u65 : (¬ (w 16 = .A)) := fun z => h420 d x4 z u194
  exact h56 d u58 u65

private theorem h1185 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x1 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d x0 z)
  have u201 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h449 d x1 x0 z)
  have u217 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h513 d u55 u72 z)
  exact h742 d u201 u217

private theorem h1187 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 14 = .U) → False := by
  intro x0 x1
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d x1 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h476 d x0 u65 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h503 d u53 x1 z)
  exact h752 d u208 u215

private theorem h1188 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (¬ (w 12 = .C)) → (Compatible (w 4) (w 17)) → (w 9 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1116 d x0 z
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h400 d x3 x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1120 d z u54
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 u50 x1 z)
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x4 x2 z u189 x6 x7
  exact h369 d x5 u52 u181

private theorem h1189 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 12 = .C)) → (¬ (w 11 = .G)) → (w 14 = .U) → (Compatible (w 15) (w 17)) → (w 15 = .C) → (Compatible (w 10) (w 19)) → (Compatible (w 4) (w 17)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u46 : (¬ (w 11 = .U)) := fun z => h1187 d z x2
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d x2 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x10 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h1188 d z x0 x6 x8 x9 x10 x11 x12
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d u45 u46 z x1)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d u47 z
  have u209 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h481 d u47 u76 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h510 d u56 x4 z)
  have u211 : (¬ (Compatible (w 12) (w 14))) := fun z => h739 d x7 x5 u209 z x3
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  have u49 : (¬ (w 12 = .A)) := fun z => h487 d z x2 u211
  have u50 : (¬ (w 12 = .U)) := fun z => h496 d z u65 u213
  exact h13 d u49 u50 x0 u52

private theorem h1190 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (¬ (w 15 = .U)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (w 19 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x0 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h465 d x0 x9 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h1182 d z u72 x2 x3 x5 x6 x7 x8 x10
  have u61 : (¬ (w 15 = .A)) := fun z => h1183 d z u57 x0 x1 x5
  have u64 : (¬ (w 15 = .G)) := fun z => h1184 d z u57 x0 x1 x5
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 x3 z u64)
  have u60 : (¬ (w 14 = .G)) := fun z => h1127 d z u63
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h529 d u63 u72 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d u57 z x1 u60)
  have u48 : (¬ (w 11 = .G)) := fun z => h1185 d z x0
  have u46 : (¬ (w 11 = .U)) := fun z => h1187 d z u58
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h1189 d z u48 u58 u221 u63 u205 x2 x4 x5 x6 x7 x8 x10)
  have u56 : (¬ (w 13 = .G)) := fun z => h1122 d u51 z
  have u214 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h501 d u51 u72 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z u56
  have u189 : (¬ (Compatible (w 9) (w 11))) := fun z => h725 d z u214
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  exact h400 d x5 u45 u189

private theorem h1191 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .G) → (w 8 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x1 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h50 d x0 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h365 d x1 x0 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h545 d u71 u76 z)
  exact h721 d u180 u225

private theorem h1192 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .C) → (Compatible (w 4) (w 17)) → (Compatible (w 20) (w 23)) → (¬ (w 15 = .U)) → (Compatible (w 9) (w 20)) → (w 9 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h1190 d x0 z x1 x3 x4 x5 x6 x7 x8 x9 x2)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d u59 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1126 d u59 z
  have u63 : (¬ (w 15 = .C)) := fun z => h1130 d z u68
  have u184 : (Compatible (w 8) (w 16)) := Classical.byContradiction (fun z => h381 d x7 u68 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z x3 u63 u64)
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h670 d x6 x1 u184 z x8 x2
  exact h416 d x5 u61 u193

private theorem h1193 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .A) → (w 9 = .U) → (Compatible (w 4) (w 17)) → (w 17 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h400 d x1 x0 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h1188 d x0 z x2 x1 x4 x5 x6 x7)
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  exact h501 d u51 x3 u214

private theorem h1194 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (w 11 = .C) → False := by
  intro x0 x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d x0 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h506 d u56 x0 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h477 d x1 u68 z)
  exact h752 d u208 u215

private theorem h1195 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x1 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x0 z)
  have u203 : (Compatible (w 10) (w 14)) := Classical.byContradiction (fun z => h457 d x1 x0 z)
  have u223 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h537 d u67 u72 z)
  exact h745 d u203 u223

private theorem h1196 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .U) → (Compatible (w 4) (w 17)) → (w 10 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (w 19 = .G) → (w 20 = .A) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u60 : (¬ (w 14 = .G)) := fun z => h1195 d z x2
  have u48 : (¬ (w 11 = .G)) := fun z => h1185 d z x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x2 z)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h436 d x0 x7 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h1192 d x2 x1 x8 z u198 x0 x3 x4 x5 x6)
  have u57 : (¬ (w 14 = .A)) := fun z => h1124 d z u62
  have u65 : (¬ (w 16 = .A)) := fun z => h1129 d u62 z
  have u58 : (¬ (w 14 = .U)) := fun z => h56 d z u65
  have u45 : (¬ (w 11 = .A)) := fun z => h1193 d z x0 x1 u72 x3 x4 x5 x8
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d u57 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d u59 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h1194 d u59 z
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d u45 z u47 u48)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1117 d u46 z
  have u50 : (¬ (w 12 = .U)) := fun z => h1121 d z u53
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h408 d x0 u53 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h507 d u53 u62 z)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  have u52 : (¬ (w 12 = .G)) := fun z => h453 d x2 z u202
  have u51 : (¬ (w 12 = .C)) := fun z => h497 d z u68 u213
  exact h13 d u49 u50 u51 u52

private theorem h1197 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 9 = .A) → (Compatible (w 4) (w 17)) → (w 17 = .G) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1117 d x0 z
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h399 d x1 x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1121 d z u53
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x4 x2 z u189 x6 x7
  have u51 : (¬ (w 12 = .C)) := fun z => h501 d z x3 u214
  have u52 : (¬ (w 12 = .G)) := fun z => h369 d x5 z u181
  exact h13 d u49 u50 u51 u52

private theorem h1198 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (w 9 = .A) → (Compatible (w 4) (w 17)) → (w 10 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d x3 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1197 d z x1 x2 u72 x4 x5 x6 x7
  have u48 : (¬ (w 11 = .G)) := fun z => h1185 d z x3
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1126 d x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h1194 d x0 z
  have u63 : (¬ (w 15 = .C)) := fun z => h1130 d z u68
  have u184 : (Compatible (w 8) (w 16)) := Classical.byContradiction (fun z => h381 d x5 u68 z)
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h670 d x4 x2 u184 z x6 x7
  have u62 : (¬ (w 15 = .U)) := fun z => h415 d x1 z u193
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z u62 u63 u64)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1116 d u45 z
  have u49 : (¬ (w 12 = .A)) := fun z => h1120 d z u54
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h407 d x1 u54 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h508 d u54 u61 z)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  have u52 : (¬ (w 12 = .G)) := fun z => h453 d x3 z u202
  have u51 : (¬ (w 12 = .C)) := fun z => h497 d z u68 u213
  exact h13 d u49 u50 u51 u52

private theorem h1200 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (w 9 = .A) → (Compatible (w 4) (w 17)) → (w 10 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u59 : (¬ (w 14 = .C)) := fun z => h1198 d z x1 x2 x3 x4 x5 x6 x7
  have u60 : (¬ (w 14 = .G)) := fun z => h1195 d z x3
  have u183 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h377 d x5 x0 z)
  have u204 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h461 d x3 x0 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h669 d x4 x2 u183 z x6 x7
  have u194 : (¬ (Compatible (w 9) (w 16))) := fun z => h736 d z u204
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d x1 z u192
  have u66 : (¬ (w 16 = .U)) := fun z => h419 d x1 z u194
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 u59 u60)
  exact h55 d u57 u66

private theorem h1201 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → False := by
  intro x0 x1 x2
  have u58 : (¬ (w 14 = .U)) := fun z => h1125 d z x0
  have u66 : (¬ (w 16 = .U)) := fun z => h1128 d x0 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 x1 x2)
  exact h55 d u57 u66

private theorem h1202 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (w 13 = .G) → (w 12 = .A) → (¬ (w 14 = .C)) → (w 9 = .A) → (¬ (w 14 = .G)) → (w 17 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h529 d x0 x6 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h510 d x1 x0 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d x4 z u192
  have u66 : (¬ (w 16 = .U)) := fun z => h495 d x2 z u213
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 x3 x5)
  exact h55 d u57 u66

private theorem h1203 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → False := by
  intro x0 x1 x2
  have u57 : (¬ (w 14 = .A)) := fun z => h1124 d z x0
  have u65 : (¬ (w 16 = .A)) := fun z => h1129 d x0 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d u57 z x1 x2)
  exact h56 d u58 u65

private theorem h1204 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (w 15 = .C) → (¬ (w 14 = .C)) → (¬ (w 11 = .U)) → (w 9 = .A) → (¬ (w 14 = .G)) → (¬ (w 11 = .G)) → (w 17 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u54 : (¬ (w 13 = .U)) := fun z => h1120 d x0 z
  have u56 : (¬ (w 13 = .G)) := fun z => h1202 d x1 z x0 x2 x4 x5 x7
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z u56
  exact h12 d u45 x3 u47 x6

private theorem h1205 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (w 16 = .U) → (w 15 = .C) → (¬ (w 11 = .U)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h1118 d z x0
  have u212 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h494 d x0 x2 z)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x3 u47 x4)
  have u208 : (¬ (Compatible (w 11) (w 16))) := fun z => h751 d z u212
  exact h475 d u45 x1 u208

private theorem h1206 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .U)) → (w 9 = .A) → (¬ (w 5 = .C)) → (w 18 = .G) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z x4
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x0 x2 u24)
  have u30 : (¬ (w 7 = .U)) := fun z => h1176 d z x3 x1 x0 x4 x5
  exact h39 d u21 u30

private theorem h1207 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .C)) → (Compatible (w 19) (w 25)) → (w 0 = .U) → (w 1 = .C) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x4 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x3 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x2 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z u133
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h917 d x4 u82 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z u81
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z u81
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x4
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u36 : (¬ (w 8 = .G)) := fun z => h1179 d z u19
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1180 d z x0 x1 x2 x3 x5
  have u33 : (¬ (w 8 = .A)) := fun z => h1181 d z x0 u19 u81
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 u34 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d u35 z
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z u35
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h205 d x4 u76 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z u40 x0
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z u40 x0
  have u44 : (¬ (w 10 = .G)) := fun z => h1191 d z u35
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d u43 z)
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h253 d u19 u72 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h1196 d z u152 u43 u140 u35 x1 u80 u81 x5
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x0 u40)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1206 d z u37 u23 u76 u19 u81)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d u22 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h284 d u22 u81 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h268 d u22 u37 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u27 : (¬ (w 6 = .C)) := fun z => h321 d z u80 u169
  have u28 : (¬ (w 6 = .G)) := fun z => h298 d z u35 u163
  exact h7 d u25 u26 u27 u28

private theorem h1208 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (Compatible (w 18) (w 20)) → (Compatible (w 8) (w 23)) → (Compatible (w 9) (w 21)) → (w 20 = .A) → (w 24 = .U) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z x4
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x4
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d x0 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h284 d x0 x4 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h355 d u29 x5 z)
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u138 : (¬ (Compatible (w 3) (w 6))) := fun z => h666 d z u178 x2 x3 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h321 d z u80 u169
  have u28 : (¬ (w 6 = .G)) := fun z => h197 d x6 z u138
  exact h7 d u25 u26 u27 u28

private theorem h1209 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 0 = .U) → (w 24 = .U) → (w 23 = .U) → (w 1 = .C) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x5 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x4 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d x1 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z u133
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h917 d x5 u82 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z u81
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z u81
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x5
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u36 : (¬ (w 8 = .G)) := fun z => h1179 d z u19
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z u19
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h1114 d x0 z
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h441 d x0 u88 z)
  have u197 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h433 d x0 u80 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h45 d z u76
  have u185 : (¬ (Compatible (w 8) (w 20))) := fun z => h722 d z u197
  have u34 : (¬ (w 8 = .U)) := fun z => h384 d z u81 u185
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z u34 u35 u36)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z u33
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h76 d x1 u33 z)
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h391 d u33 x3 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 u81 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1208 d z u228 u187 u199 u81 x2 x5
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h121 d x4 u32 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h338 d u32 x0 z)
  have u130 : (¬ (Compatible (w 2) (w 6))) := fun z => h630 d u108 u119 z u199 u228
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u26 : (¬ (w 6 = .U)) := fun z => h163 d u9 z u130
  have u25 : (¬ (w 6 = .A)) := fun z => h315 d z u74 u168
  exact h7 d u25 u26 u27 u28

private theorem h1210 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (¬ (Compatible (w 0) (w 23))) → (w 1 = .C) → (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (w 25 = .C) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x6 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x2 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x6
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z x7
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x6 z u143
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x6 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1149 d x0 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z x0 x1
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x4 u100)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 x3)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h28 d u2 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h175 d u9 z u133
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h917 d x6 u82 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z u81
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z u81
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1209 d z u2 u98 x0 x2 x6
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h574 d u80 x5 z)
  exact h1207 d u39 u232 u2 x2 x6 x7

private theorem h1211 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (¬ (w 9 = .C)) → (w 4 = .C) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d x0 z x1)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h555 d u73 x3 z)
  have u148 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h237 d x2 u40 z)
  exact h699 d u148 u228

private theorem h1212 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (w 14 = .A) → (Compatible (w 15) (w 17)) → (¬ (w 11 = .U)) → (Compatible (w 9) (w 20)) → (¬ (w 11 = .G)) → (Compatible (w 10) (w 19)) → (w 18 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u45 : (¬ (w 11 = .A)) := fun z => h1116 d z x0
  have u211 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h488 d x0 x1 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d u45 x3 z x5)
  have u209 : (¬ (Compatible (w 11) (w 18))) := fun z => h739 d x4 x6 z u211 x2
  exact h481 d u47 x7 u209

private theorem h1213 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 5 = .U)) → (¬ (w 9 = .C)) → (Compatible (w 19) (w 25)) → (w 20 = .U) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x5
  have u17 : (¬ (w 4 = .A)) := fun z => h1088 d z x4
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z x4
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z u19
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d x0 z
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z x0
  have u44 : (¬ (w 10 = .G)) := fun z => h1191 d z x0
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h205 d x5 u76 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z u40 x2
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z u40 x2
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x1 u23 u24)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d u41 u42 z u44)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d u21 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h283 d u21 x4 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d u43 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h465 d u43 u80 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h1185 d z u43
  have u60 : (¬ (w 14 = .G)) := fun z => h1195 d z u43
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h253 d u19 u72 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h321 d z u80 u169
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d u28 x0 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d u21 z u156
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x2 u40)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 x4 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1197 d z u37 u152 u72 u140 x0 x3 x6
  have u59 : (¬ (w 14 = .C)) := fun z => h1198 d z u37 u152 u43 u140 x0 x3 x6
  have u64 : (¬ (w 15 = .G)) := fun z => h1200 d z u37 u152 u43 u140 x0 x3 x6
  have u61 : (¬ (w 15 = .A)) := fun z => h1201 d z u59 u60
  have u62 : (¬ (w 15 = .U)) := fun z => h1203 d z u59 u60
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z u64)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h529 d u63 u72 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1204 d z u63 u59 u46 u37 u60 u48 u72
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d u37 z u192
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 u59 u60)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1205 d z u66 u63 u46 u48
  have u50 : (¬ (w 12 = .U)) := fun z => h1212 d z u57 u221 u46 u198 u48 u205 u76
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h1122 d u51 z
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z u56
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h475 d u45 u66 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h504 d u54 u57 z)
  exact h752 d u208 u215

private theorem h1214 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 9 = .C)) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x3 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h172 d u10 x0 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1171 d x0 z x1)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h83 d x3 u74 z)
  have u120 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h125 d x4 u40 z)
  exact h633 d u110 u120 u132 x2 x5

private theorem h1215 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .C)) → (Compatible (w 19) (w 25)) → (w 0 = .A) → (w 1 = .C) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x4 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d x3 u88 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x2 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z u133
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h917 d x4 z u81)
  have u17 : (¬ (w 4 = .A)) := fun z => h1088 d z u82
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z u82
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u36 : (¬ (w 8 = .G)) := fun z => h1179 d z u19
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1211 d z x0 u19 u82
  have u33 : (¬ (w 8 = .A)) := fun z => h1214 d z x0 x1 x2 x3 x5
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 u34 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d u35 z
  have u44 : (¬ (w 10 = .G)) := fun z => h1191 d z u35
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1213 d u35 z x0 x1 u82 x4 x5)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h205 d x4 u76 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1009 d z u40 x0
  have u42 : (¬ (w 10 = .U)) := fun z => h1010 d z u40 x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d u22 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d u41 u42 z u44)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h351 d u29 u82 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h49 d u43 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h465 d u43 u80 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h1185 d z u43
  have u60 : (¬ (w 14 = .G)) := fun z => h1195 d z u43
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h253 d u19 u72 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h229 d u19 z u146
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d u25 u26 z u28)
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h317 d u27 u76 z)
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u38 : (¬ (w 9 = .U)) := fun z => h335 d u29 z u173
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x0 u40)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 u82 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1197 d z u37 u152 u72 u140 u35 x1 x5
  have u59 : (¬ (w 14 = .C)) := fun z => h1198 d z u37 u152 u43 u140 u35 x1 x5
  have u64 : (¬ (w 15 = .G)) := fun z => h1200 d z u37 u152 u43 u140 u35 x1 x5
  have u61 : (¬ (w 15 = .A)) := fun z => h1201 d z u59 u60
  have u62 : (¬ (w 15 = .U)) := fun z => h1203 d z u59 u60
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z u64)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h529 d u63 u72 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1204 d z u63 u59 u46 u37 u60 u48 u72
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u58 : (¬ (w 14 = .U)) := fun z => h411 d u37 z u192
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 u59 u60)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1212 d z u57 u221 u46 u198 u48 u205 u76
  have u52 : (¬ (w 12 = .G)) := fun z => h1205 d z u66 u63 u46 u48
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h1122 d u51 z
  have u47 : (¬ (w 11 = .C)) := fun z => h53 d z u56
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h475 d u45 u66 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h504 d u54 u57 z)
  exact h752 d u208 u215

private theorem h1216 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (w 11 = .A) → False := by
  intro x0 x1
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h504 d u54 x0 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h475 d x1 u66 z)
  exact h752 d u208 u215

private theorem h1217 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 11 = .A) → False := by
  intro x0 x1
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d x1 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d x0 z)
  have u201 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h448 d x0 x1 z)
  have u217 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h512 d u54 u69 z)
  exact h742 d u201 u217

private theorem h1218 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .A) → (w 8 = .U) → False := by
  intro x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x1 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d x0 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h364 d x1 x0 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h544 d u70 u73 z)
  exact h721 d u180 u225

private theorem h1221 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .C) → (¬ (w 15 = .C)) → (w 12 = .C) → (w 13 = .A) → (w 10 = .U) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1126 d x0 z
  have u194 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h421 d x5 u68 z)
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h497 d x2 u68 z)
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h736 d u194 z
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d u213 z
  have u61 : (¬ (w 15 = .A)) := fun z => h460 d x4 z u204
  have u62 : (¬ (w 15 = .U)) := fun z => h507 d x3 z u216
  exact h16 d u61 u62 x1 u64

private theorem h1224 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (w 10 = .U) → False := by
  intro x0 x1
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u203 : (Compatible (w 10) (w 14)) := Classical.byContradiction (fun z => h456 d x1 x0 z)
  have u223 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h536 d u66 u69 z)
  exact h745 d u203 u223

private theorem h1225 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 8 = .U) → False := by
  intro x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x1 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u159 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h280 d x0 u73 z)
  have u172 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h331 d u29 x1 z)
  exact h711 d u159 u172

private theorem h1226 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (¬ (w 5 = .U)) → (¬ (w 5 = .G)) → (w 19 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x0 z
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h321 d x0 x3 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x1 u23 x2)
  exact h283 d u21 x4 u160

private theorem h1227 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (¬ (w 6 = .C)) → (Compatible (w 18) (w 20)) → (Compatible (w 8) (w 23)) → (Compatible (w 9) (w 21)) → (w 24 = .A) → (w 3 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d x0 z
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h356 d u30 x5 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x1 z)
  have u138 : (¬ (Compatible (w 3) (w 6))) := fun z => h666 d z u178 x3 x4 x2
  exact h197 d x6 u28 u138

private theorem h1228 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → (¬ (w 1 = .G)) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3
  have u20 : (¬ (w 4 = .G)) := fun z => h1169 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z x3
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x2 z u143
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x2 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x2 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x0 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x0 z
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x0 z
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 x1 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 x0 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u94 : (¬ (w 23 = .U)) := fun z => h1210 d z u113 u7 u4 u99 u103 x2 x3
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x0 u94 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h1148 d u93 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d u1 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h176 d u10 z u133
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h917 d x2 z u81)
  have u17 : (¬ (w 4 = .A)) := fun z => h1088 d z u82
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z u82
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z u19
  have u36 : (¬ (w 8 = .G)) := fun z => h1179 d z u19
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h574 d u80 u103 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1215 d z u232 u1 u7 x2 x3)
  have u76 : (¬ (w 18 = .G)) := fun z => h1114 d u39 z
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h441 d u39 u88 z)
  have u197 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h433 d u39 u80 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h45 d z u76
  have u185 : (¬ (Compatible (w 8) (w 20))) := fun z => h722 d z u197
  have u33 : (¬ (w 8 = .A)) := fun z => h383 d z u82 u185
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d u33 z u35 u36)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d u1 u34 z)
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h392 d u34 u93 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h555 d u73 u82 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u27 : (¬ (w 6 = .C)) := fun z => h1226 d z u22 u24 u80 u82
  have u21 : (¬ (w 5 = .A)) := fun z => h1227 d z u27 u228 u187 u199 u97 x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h121 d u7 u32 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h338 d u32 u39 z)
  have u130 : (¬ (Compatible (w 2) (w 6))) := fun z => h630 d u108 u119 z u199 u228
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u25 : (¬ (w 6 = .A)) := fun z => h164 d u10 z u130
  have u26 : (¬ (w 6 = .U)) := fun z => h316 d z u73 u168
  exact h7 d u25 u26 u27 u28

private theorem h1229 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 23 = .G)) → (¬ (w 23 = .C)) → False := by
  intro x0 x1 x2
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h1141 d x0 z
  have u94 : (¬ (w 23 = .U)) := fun z => h1153 d z u101
  exact h24 d u93 u94 x2 x1

private theorem h1230 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .U) → (¬ (Compatible (w 2) (w 23))) → (¬ (Compatible (w 0) (w 24))) → (¬ (w 0 = .G)) → (¬ (w 24 = .C)) → (¬ (w 24 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u97 : (¬ (w 24 = .A)) := fun z => h1149 d x0 z
  have u9 : (¬ (w 2 = .A)) := fun z => h183 d z x0 x1
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z x4 x5)
  have u2 : (¬ (w 0 = .U)) := fun z => h28 d z u9
  have u1 : (¬ (w 0 = .A)) := fun z => h99 d z u98 x2
  exact h1 d u1 u2 x6 x3

private theorem h1231 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .G)) → (¬ (w 23 = .C)) → (w 3 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h762 d x3 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x2 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h598 d u88 z u238
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z x3
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x2 z u143
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x2 z
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z x0 x1
  have u90 : (¬ (w 22 = .U)) := fun z => h1229 d z x0 x1
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d u89 u90 u91 z)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d u92 z
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d u92 z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h1228 d u92 z x2 x3)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h114 d u8 x2 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h154 d u8 u103 z)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h642 d z u117 x3
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u94 : (¬ (w 23 = .U)) := fun z => h1230 d z u135 u114 u4 u99 u100 u3
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d u92 u94 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h1148 d u93 z
  have u10 : (¬ (w 2 = .U)) := fun z => h1052 d u93 z u8 u91 u89
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u1 : (¬ (w 0 = .A)) := fun z => h27 d z u10
  have u2 : (¬ (w 0 = .U)) := fun z => h100 d z u97 u114
  exact h1 d u1 u2 u3 u4

private theorem h1232 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x1)
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h762 d u235 z
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z u235
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x1
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x1
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u104 : (¬ (w 25 = .G)) := fun z => h221 d x0 z u144
  have u100 : (¬ (w 24 = .G)) := fun z => h217 d x0 z u143
  have u95 : (¬ (w 23 = .C)) := fun z => h602 d u88 z u239
  have u91 : (¬ (w 22 = .C)) := fun z => h598 d u88 z u238
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1231 d z u95 x0 u235)
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d u96 z
  have u103 : (¬ (w 25 = .C)) := fun z => h1155 d u96 z
  have u92 : (¬ (w 22 = .G)) := fun z => h62 d z u103
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h861 d z u100 u99 u103 u92 u104 u91)
  have u98 : (¬ (w 24 = .U)) := fun z => h1157 d z u101
  have u82 : (¬ (w 20 = .U)) := fun z => h592 d z u101 u237
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h917 d x0 u82 z)
  have u102 : (¬ (w 25 = .U)) := fun z => h1156 d u97 z
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h1053 d u96 u91 x0 z u81)
  exact h59 d u89 u102

private theorem h1233 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .A) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := by
  intro x0 x1 x2
  have u90 : (¬ (w 22 = .U)) := fun z => h1145 d z x0
  have u102 : (¬ (w 25 = .U)) := fun z => h1156 d x0 z
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x1 x2)
  exact h59 d u89 u102

private theorem h1234 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .U) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := by
  intro x0 x1 x2
  have u89 : (¬ (w 22 = .A)) := fun z => h1144 d z x0
  have u101 : (¬ (w 25 = .A)) := fun z => h1157 d x0 z
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x1 x2)
  exact h60 d u90 u101

private theorem h1235 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .C)) → (w 22 = .U) → (¬ (w 23 = .C)) → (¬ (w 1 = .G)) → (w 23 = .G) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x5
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x5
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x5
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u91 : (¬ (w 22 = .C)) := fun z => h1142 d z x4
  have u84 : (¬ (w 20 = .G)) := fun z => h1067 d x3 x4 x1 x2 z x0 u91 x5
  exact h797 d u13 u84 x0

private theorem h1236 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 8 = .U) → False := by
  intro x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x1 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x0 z)
  have u147 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h231 d x0 x1 z)
  have u227 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h551 d u73 u78 z)
  exact h696 d u147 u227

private theorem h1237 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → (w 3 = .A) → False := by
  intro x0 x1
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x1 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x0 z)
  have u137 : (Compatible (w 3) (w 4)) := Classical.byContradiction (fun z => h191 d x1 x0 z)
  have u230 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h563 d u77 u86 z)
  exact h665 d u137 u230

private theorem h1239 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (¬ (w 5 = .C)) → (¬ (w 6 = .C)) → (¬ (w 5 = .U)) → (¬ (w 8 = .G)) → (¬ (w 8 = .U)) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u76 : (¬ (w 18 = .G)) := fun z => h1114 d x0 z
  have u35 : (¬ (w 8 = .C)) := fun z => h45 d z u76
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z x5 u35 x4)
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z u33
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 x3 x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h270 d u24 x0 z)
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h286 d u24 x7 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u26 : (¬ (w 6 = .U)) := fun z => h296 d z u33 u163
  have u25 : (¬ (w 6 = .A)) := fun z => h319 d z x6 u169
  exact h7 d u25 u26 x2 u28

private theorem h1240 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (¬ (w 5 = .C)) → (¬ (w 5 = .U)) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u21 : (¬ (w 5 = .A)) := fun z => h1092 d z x0
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h320 d x0 x3 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 x2 x1 z)
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  exact h286 d u24 x4 u160

private theorem h1241 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (¬ (w 5 = .C)) → (¬ (w 5 = .U)) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u31 : (¬ (w 7 = .C)) := fun z => h1099 d x0 z
  have u170 : (Compatible (w 6) (w 20)) := Classical.byContradiction (fun z => h326 d x0 x4 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  have u176 : (¬ (Compatible (w 7) (w 19))) := fun z => h719 d u170 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x2 x1 u24)
  have u30 : (¬ (w 7 = .U)) := fun z => h348 d z x3 u176
  exact h39 d u21 u30

private theorem h1244 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 4 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x1 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u145 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h223 d x1 x0 z)
  have u176 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h347 d u29 u78 z)
  exact h690 d u145 u176

private theorem h1246 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 9 = .C)) → (w 6 = .C) → (w 4 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x3
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d x0 z
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x4 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h1174 d x2 u76 z u22
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x1 u40)
  exact h235 d x3 u38 u148

private theorem h1248 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → False := by
  intro x0 x1 x2
  have u36 : (¬ (w 8 = .G)) := fun z => h1103 d z x0
  have u76 : (¬ (w 18 = .G)) := fun z => h1114 d x0 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d x1 x2 z u36)
  exact h45 d u35 u76

private theorem h1250 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (¬ (w 9 = .C)) → (w 19 = .A) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x0 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h386 d x0 x4 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1115 d z u75
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u37 : (¬ (w 9 = .A)) := fun z => h431 d z x3 u197
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z x2 u197
  exact h10 d u37 u38 x1 u40

private theorem h1253 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (w 4 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x1
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d x1 z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x1 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x0
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x0 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u33 : (¬ (w 8 = .A)) := fun z => h1026 d u21 z
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 u34
  have u35 : (¬ (w 8 = .C)) := fun z => h1246 d z u39 x0 x1 x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h386 d u36 x2 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x0 u36 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1115 d z u75
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u37 : (¬ (w 9 = .A)) := fun z => h431 d z u78 u197
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d u21 z u156
  exact h10 d u37 u38 u39 u40

private theorem h1254 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (¬ (w 9 = .C)) → (w 1 = .A) → (w 0 = .G) → (Compatible (w 19) (w 25)) → (w 19 = .U) → (w 20 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x3 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x0 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h173 d u11 x0 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h386 d x0 x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1115 d z u75
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h86 d x3 u75 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x4 x7
  have u37 : (¬ (w 9 = .A)) := fun z => h431 d z x5 u197
  have u38 : (¬ (w 9 = .U)) := fun z => h123 d x2 z u120
  exact h10 d u37 u38 x1 u40

private theorem h1255 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 1 = .A) → (w 0 = .G) → (¬ (w 6 = .C)) → (Compatible (w 19) (w 25)) → (¬ (w 8 = .U)) → (w 19 = .U) → (w 20 = .C) → (w 21 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x2 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d x0 z
  have u33 : (¬ (w 8 = .A)) := fun z => h1026 d x0 z
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h119 d x1 u30 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 x5
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x3 z)
  have u130 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h165 d u11 u28 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1254 d z u39 x1 x2 x4 x6 x7 x9
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x5 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d u35 z
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d x2 u35 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d u28 u35 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x7 z)
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h630 d u108 u119 u130 z u228
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u37 : (¬ (w 9 = .A)) := fun z => h439 d z x8 u199
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d x0 z u156
  exact h10 d u37 u38 u39 u40

private theorem h1256 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 9 = .C)) → (¬ (w 5 = .A)) → (w 20 = .C) → (w 3 = .A) → (w 24 = .G) → (w 23 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x3
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x4
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u27 : (¬ (w 6 = .C)) := fun z => h1253 d z u17 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x4 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1102 d x0 z
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h393 d x0 x6 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z x0
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x3 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d x2 u22 u23 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h286 d u24 x3 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d u17 z u148
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h357 d u31 x5 z)
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x1 u40)
  have u25 : (¬ (w 6 = .A)) := fun z => h319 d z u78 u169
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h439 d u37 u86 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d u25 z u27 u28)
  have u138 : (¬ (Compatible (w 3) (w 6))) := fun z => h666 d z u178 u187 u199 u228
  exact h195 d x4 u26 u138

private theorem h1257 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (w 10 = .A) → False := by
  intro x0 x1
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d x1 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u201 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h447 d x1 x0 z)
  have u217 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h511 d u53 u70 z)
  exact h742 d u201 u217

private theorem h1262 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .C) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → False := by
  intro x0 x1 x2
  have u60 : (¬ (w 14 = .G)) := fun z => h1127 d z x0
  have u68 : (¬ (w 16 = .G)) := fun z => h1130 d x0 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d x2 x1 z u60)
  exact h57 d u59 u68

private theorem h1265 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 11 = .C)) → (w 15 = .G) → (¬ (w 11 = .A)) → (w 16 = .U) → (w 10 = .A) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u46 : (¬ (w 11 = .U)) := fun z => h1257 d z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d x2 u46 x0 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1119 d u48 z
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h410 d x5 u55 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h509 d u55 x1 z)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  have u208 : (¬ (Compatible (w 11) (w 16))) := fun z => h753 d z u216
  have u213 : (¬ (Compatible (w 12) (w 16))) := fun z => h757 d z u216
  have u50 : (¬ (w 12 = .U)) := fun z => h451 d x4 z u202
  exact h984 d x3 u208 u213 u51 x0 u50 u46

private theorem h1266 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (Compatible (w 4) (w 17)) → (w 17 = .U) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d x0 z
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h402 d x4 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1122 d z u56
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x3 x1 z u189 x6 x7
  have u49 : (¬ (w 12 = .A)) := fun z => h499 d z x2 u214
  have u50 : (¬ (w 12 = .U)) := fun z => h367 d x5 z u181
  exact h13 d u49 u50 u51 u52

private theorem h1269 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h1124 d x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h1128 d z u66
  have u184 : (Compatible (w 8) (w 16)) := Classical.byContradiction (fun z => h379 d x5 u66 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z x1)
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h670 d x3 x2 u184 z x6 x7
  exact h418 d x4 u63 u193

private theorem h1270 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .U) → (Compatible (w 4) (w 17)) → (w 10 = .A) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u183 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h375 d x5 x0 z)
  have u204 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h459 d x2 x0 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h669 d x3 x1 u183 z x6 x7
  have u194 : (¬ (Compatible (w 9) (w 16))) := fun z => h736 d z u204
  have u59 : (¬ (w 14 = .C)) := fun z => h414 d x4 z u192
  have u67 : (¬ (w 16 = .C)) := fun z => h422 d x4 z u194
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1203 d x0 u59 z)
  exact h58 d u60 u67

private theorem h1271 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (w 14 = .G) → False := by
  intro x0 x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x1 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d x0 z)
  have u208 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h478 d x0 u67 z)
  have u215 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h505 d u55 x1 z)
  exact h752 d u208 u215

private theorem h1272 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .A) → (¬ (w 14 = .A)) → (¬ (w 11 = .C)) → (¬ (w 11 = .U)) → (Compatible (w 10) (w 19)) → (w 17 = .U) → (Compatible (w 9) (w 20)) → (w 9 = .G) → (w 18 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u58 : (¬ (w 14 = .U)) := fun z => h1125 d z x0
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h527 d x0 x5 z)
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h731 d z u221
  have u59 : (¬ (w 14 = .C)) := fun z => h414 d x7 z u192
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d x1 u58 u59 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h1271 d z u60
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x3 x2 u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1116 d u45 z
  have u209 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h479 d u45 x8 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h508 d u54 x0 z)
  have u211 : (¬ (Compatible (w 12) (w 14))) := fun z => h739 d x6 x4 u209 z u221
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h982 d u45 u216 z u50 u59 u58)
  exact h489 d u51 u60 u211

private theorem h1274 {w : Sequence 26} (d : UniqueDesigns w target) : (w 10 = .U) → (w 8 = .A) → False := by
  intro x0 x1
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x1 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d x0 z)
  have u180 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h363 d x1 x0 z)
  have u225 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h543 d u69 u74 z)
  exact h721 d u180 u225

private theorem h1275 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (w 10 = .A) → False := by
  intro x0 x1
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d x1 z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d x0 z)
  have u203 : (Compatible (w 10) (w 14)) := Classical.byContradiction (fun z => h455 d x1 x0 z)
  have u223 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h535 d u65 u70 z)
  exact h745 d u203 u223

private theorem h1277 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u71 : (¬ (w 17 = .C)) := fun z => h1111 d x3 z
  have u44 : (¬ (w 10 = .G)) := fun z => h50 d z u71
  have u43 : (¬ (w 10 = .C)) := fun z => h1107 d x3 z
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d u41 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h1266 d z x1 u70 x2 x3 x4 x5 x6
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h1216 d x0 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1269 d x0 z x1 x2 x3 x4 x5 x6)
  exact h1265 d u47 u64 u45 u66 u41 x3

private theorem h1278 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .C)) → (w 1 = .A) → (w 0 = .G) → (Compatible (w 19) (w 25)) → (w 20 = .C) → (w 3 = .A) → (w 24 = .G) → (w 23 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x5 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x4
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x4
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x5
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1253 d z u17 x4
  have u21 : (¬ (w 5 = .A)) := fun z => h1255 d z x1 x2 u27 x3 u34 u78 x4 u86 x8
  have u36 : (¬ (w 8 = .G)) := fun z => h1254 d z x0 x1 x2 x3 u78 x4 x8
  have u35 : (¬ (w 8 = .C)) := fun z => h1256 d z x0 u21 x4 x5 x6 x7
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z u34 u35 u36)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1171 d u33 z x0)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h203 d x5 u74 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h1107 d u40 z
  have u71 : (¬ (w 17 = .C)) := fun z => h1111 d u40 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h438 d u40 x4 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h50 d z u71
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z u33
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d u41 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h463 d u41 u78 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1257 d z u41
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h251 d u17 u70 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h1266 d z u152 u70 u140 u40 u33 x3 x8
  have u62 : (¬ (w 15 = .U)) := fun z => h1270 d z u152 u41 u140 u40 u33 x3 x8
  have u58 : (¬ (w 14 = .U)) := fun z => h1275 d z u41
  have u57 : (¬ (w 14 = .A)) := fun z => h1277 d z u152 u140 u40 u33 x3 x8
  have u61 : (¬ (w 15 = .A)) := fun z => h1272 d z u57 u47 u46 u205 u70 u198 u40 u74
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z u58 u57
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d u61 u62 u63 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1126 d z u64
  have u67 : (¬ (w 16 = .C)) := fun z => h1131 d u64 z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 u58 u59 z)
  exact h58 d u60 u67

private theorem h1279 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 4 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u27 : (¬ (w 6 = .C)) := fun z => h1253 d z x1 x2
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x1
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d x1 z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x1 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1103 d z x0
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1248 d x0 z u34)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1239 d x0 z u27 u22 u36 u34 u78 x2)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h354 d u32 x2 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h338 d u32 x0 z)
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u26 : (¬ (w 6 = .U)) := fun z => h227 d x1 z u146
  have u25 : (¬ (w 6 = .A)) := fun z => h315 d z u74 u168
  exact h7 d u25 u26 u27 u28

private theorem h1281 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → False := by
  intro x0 x1 x2
  have u35 : (¬ (w 8 = .C)) := fun z => h1102 d z x0
  have u75 : (¬ (w 18 = .C)) := fun z => h1115 d x0 z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x1 x2 u35 z)
  exact h46 d u36 u75

private theorem h1282 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (Compatible (w 19) (w 25)) → (w 20 = .C) → (w 3 = .A) → (w 24 = .G) → (¬ (w 1 = .G)) → (w 23 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x2
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x3
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u39 : (¬ (w 9 = .C)) := fun z => h1279 d z u17 x2
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d x0 x2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1278 d u39 z x0 x1 x2 x3 x4 x6 x7
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 x5)
  exact h112 d u6 x3 u117

private theorem h1283 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (¬ (w 23 = .C)) → (w 23 = .G) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u91 : (¬ (w 22 = .C)) := fun z => h1142 d z x2
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 x3
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x2 z
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 x3
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x4
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x3 z u15 u91 x4
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x4)
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1235 d z x0 x1 u8 x2 x4)
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z u13
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h572 d u78 u101 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h1282 d z u232 u83 u13 u100 u8 x2 u235
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1071 d z u4 u8 x3 u83 u91 x4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d u3 x2 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d u3 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h642 d u114 z u235
  exact h887 d x0 u117 u124 u7 u8 u16 u15 u144

private theorem h1284 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 3 = .U) → (w 22 = .A) → (w 24 = .G) → (¬ (w 1 = .G)) → (w 23 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d x0 x5 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d x0 x3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h642 d u114 z x6
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z x2 u124
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x1 u117
  exact h2 d u5 u6 u7 x4

private theorem h1287 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u30 : (¬ (w 7 = .U)) := fun z => h1096 d x0 z
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h319 d x0 x3 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h39 d z u30
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 x1 x2 z)
  exact h286 d u24 x4 u160

private theorem h1288 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .A) → (w 4 = .U) → False := by
  intro x0 x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x0 z)
  have u145 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h224 d x1 x0 z)
  have u176 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h348 d u30 u77 z)
  exact h690 d u145 u176

private theorem h1289 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .A)) → (w 19 = .A) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h1240 d z x1 x0 x3 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h1241 d z x1 x0 x3 x5
  have u25 : (¬ (w 6 = .A)) := fun z => h1287 d z x0 x1 x4 x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d x2 x0 x1 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d u25 u26 z u28)
  exact h1095 d u24 u27

private theorem h1290 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .G)) → (¬ (w 8 = .A)) → (¬ (w 9 = .C)) → (w 4 = .U) → (w 19 = .U) → (w 1 = .U) → (w 20 = .C) → (w 0 = .G) → (w 21 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x3 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1250 d z x2 u77 x4 x6
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x7 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1014 d z x0 x2
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d x1 u34 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d x7 u35 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z u35
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x6 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d x3 z u148
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x2 x0)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h440 d u38 x8 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1289 d z u23 u21 u77 x4 x6)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d u22 z
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h120 d x5 u29 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h335 d u29 u38 z)
  have u130 : (¬ (Compatible (w 2) (w 6))) := fun z => h630 d u108 u119 z u199 u228
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u28 : (¬ (w 6 = .G)) := fun z => h165 d u11 z u130
  have u27 : (¬ (w 6 = .C)) := fun z => h317 d z u76 u168
  exact h7 d u25 u26 u27 u28

private theorem h1291 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (¬ (w 9 = .C)) → (w 21 = .A) → (w 4 = .U) → (w 19 = .U) → (w 1 = .U) → (w 20 = .C) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1290 d z x0 x1 x3 x4 x5 x6 x7 x2)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h438 d u40 x6 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1281 d u40 x0 z)
  have u227 : (¬ (Compatible (w 18) (w 19))) := fun z => h740 d u198 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  exact h551 d u73 x4 u227

private theorem h1292 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 4 = .U) → False := by
  intro x0 x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x1 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u147 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h232 d x1 x0 z)
  have u227 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h552 d u74 u77 z)
  exact h696 d u147 u227

private theorem h1293 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .U) → (w 1 = .U) → (w 20 = .C) → (w 0 = .G) → (w 3 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x2
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x2
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x4 z)
  have u230 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h564 d x0 u85 z)
  have u137 : (¬ (Compatible (w 3) (w 4))) := fun z => h665 d z u230
  have u17 : (¬ (w 4 = .A)) := fun z => h192 d x4 z u137
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1291 d u33 z u85 u18 x0 x1 x2 x3)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1248 d u39 u33 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1289 d u22 z u21 u77 x0 x2)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h354 d u32 x2 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h338 d u32 u39 z)
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u25 : (¬ (w 6 = .A)) := fun z => h228 d u18 z u146
  have u26 : (¬ (w 6 = .U)) := fun z => h316 d z u73 u168
  exact h7 d u25 u26 u27 u28

private theorem h1294 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 9 = .C) → (w 4 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1248 d x1 u33 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d x0 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h354 d u32 x3 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h338 d u32 x1 z)
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  have u25 : (¬ (w 6 = .A)) := fun z => h228 d x2 z u146
  have u26 : (¬ (w 6 = .U)) := fun z => h316 d z u73 u168
  exact h7 d u25 u26 u27 u28

private theorem h1295 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 4 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z x1
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1248 d x0 u33 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u23 : (¬ (w 5 = .C)) := fun z => h1294 d z x0 x1 x2
  have u26 : (¬ (w 6 = .U)) := fun z => h1240 d z u23 u22 u77 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h1241 d z u23 u22 u77 x2
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1095 d u24 z
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h270 d u24 x0 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  exact h295 d u25 u34 u163

private theorem h1296 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .U) → (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h1125 d x0 z
  have u62 : (¬ (w 15 = .U)) := fun z => h1129 d z u65
  have u184 : (Compatible (w 8) (w 16)) := Classical.byContradiction (fun z => h380 d x5 u65 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z x1)
  have u193 : (¬ (Compatible (w 9) (w 15))) := fun z => h670 d x3 x2 u184 z x6 x7
  exact h418 d x4 u63 u193

private theorem h1299 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .C) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u43 : (¬ (w 10 = .C)) := fun z => h1107 d x3 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x4
  have u71 : (¬ (w 17 = .C)) := fun z => h1111 d x3 z
  have u44 : (¬ (w 10 = .G)) := fun z => h50 d z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d x0 z
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h402 d x3 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1122 d z u56
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x2 x1 z u189 x5 x6
  have u50 : (¬ (w 12 = .U)) := fun z => h500 d z u69 u214
  have u49 : (¬ (w 12 = .A)) := fun z => h368 d x4 z u181
  exact h13 d u49 u50 u51 u52

private theorem h1300 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .G) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (¬ (w 11 = .C)) → (Compatible (w 10) (w 19)) → (w 10 = .U) → (Compatible (w 9) (w 20)) → (w 9 = .G) → (w 18 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u45 : (¬ (w 11 = .A)) := fun z => h1217 d x5 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d x5 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h1271 d z x0
  have u194 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h422 d x7 u67 z)
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h736 d u194 z
  have u61 : (¬ (w 15 = .A)) := fun z => h460 d x5 z u204
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d u61 z x1 x2)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h528 d u62 u69 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d u45 z x3 u48)
  have u209 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h480 d u46 x8 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h1041 d u46 u67 u62 z)
  have u211 : (¬ (Compatible (w 12) (w 14))) := fun z => h739 d x6 x4 u209 z u221
  exact h489 d u51 x0 u211

private theorem h1301 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (Compatible (w 9) (w 20)) → (Compatible (w 3) (w 18)) → (w 9 = .G) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u47 : (¬ (w 11 = .C)) := fun z => h1299 d z x1 x4 x5 x6 x7 x8
  have u43 : (¬ (w 10 = .C)) := fun z => h1107 d x5 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x6
  have u71 : (¬ (w 17 = .C)) := fun z => h1111 d x5 z
  have u44 : (¬ (w 10 = .G)) := fun z => h50 d z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x6 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1296 d z x0 x1 x4 x5 x6 x7 x8
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z u58 u57
  have u60 : (¬ (w 14 = .G)) := fun z => h1300 d z u63 x0 u47 x2 u42 x3 x5 u73
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d u57 u58 z u60)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h414 d x5 u59 z)
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d u192 z
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x4 x1 z u192 x7 x8
  have u62 : (¬ (w 15 = .U)) := fun z => h528 d z u69 u221
  have u61 : (¬ (w 15 = .A)) := fun z => h376 d x6 z u183
  exact h16 d u61 u62 u63 x0

private theorem h1302 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 4 = .U) → (w 20 = .C) → (Compatible (w 19) (w 25)) → (w 3 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z x1 x2
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x1 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x0
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d x0 z u39)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h204 d x4 u73 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h1107 d u40 z
  have u71 : (¬ (w 17 = .C)) := fun z => h1111 d u40 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h438 d u40 x2 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h50 d z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h1217 d u42 z
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h464 d u42 u77 z)
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h252 d x1 u69 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h1299 d z u152 u140 u40 x0 x3 x5
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1301 d z u152 u205 u198 u140 u40 x0 x3 x5)
  have u59 : (¬ (w 14 = .C)) := fun z => h1126 d z u64
  have u67 : (¬ (w 16 = .C)) := fun z => h1131 d u64 z
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d u58 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h1187 d z u58
  have u50 : (¬ (w 12 = .U)) := fun z => h1033 d z u64 u65 u46 u47
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1119 d u48 z
  have u52 : (¬ (w 12 = .G)) := fun z => h1123 d z u55
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h410 d u40 u55 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d z u50 u51 u52)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  exact h452 d u42 u49 u202

private theorem h1303 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (¬ (w 5 = .C)) → (¬ (w 8 = .U)) → (w 4 = .U) → (w 20 = .C) → (w 3 = .U) → (w 24 = .G) → (w 23 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z x3
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 x2
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z x3 x4
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z x3
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x5 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1093 d z x0
  have u138 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h196 d x5 x0 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1016 d u24 z
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h357 d u31 x6 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x2 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h393 d u35 x7 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x4 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h666 d u138 u178 u187 z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d x3 z u148
  have u38 : (¬ (w 9 = .U)) := fun z => h440 d z u85 u199
  exact h10 d u37 u38 u39 u40

private theorem h1304 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .A)) → (¬ (w 5 = .C)) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h1240 d z x3 x0 x4 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h1241 d z x3 x0 x4 x5
  exact h7 d x2 u26 x1 u28

private theorem h1305 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 6 = .G) → (Compatible (w 1) (w 7)) → (w 5 = .U) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (w 20 = .C) → (w 0 = .G) → (w 21 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x7 z)
  have u130 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h165 d u11 x1 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d x7 x0 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d x1 x0 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x6 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h630 d u108 x2 u130 z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h268 d x3 z u156
  have u38 : (¬ (w 9 = .U)) := fun z => h440 d z x8 u199
  exact h10 d u37 u38 x5 x4

private theorem h1306 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .C)) → (¬ (w 6 = .A)) → (¬ (w 5 = .C)) → (¬ (w 8 = .U)) → (¬ (w 9 = .C)) → (¬ (w 8 = .A)) → (¬ (w 5 = .A)) → (w 19 = .A) → (w 1 = .U) → (w 20 = .C) → (Compatible (w 19) (w 25)) → (w 0 = .G) → (w 21 = .A) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x5 x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x11 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1304 d z x0 x1 x2 x7 x9)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h120 d x8 u29 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d x1 u26 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h1305 d z u28 u119 u22 u40 x4 x9 x11 x12
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x5 x3 u35 z)
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h967 d z x1 x6 x2 x0 x5 u35
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h173 d u11 u36 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h335 d u29 z u173
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h86 d x11 u75 z)
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x10 x13
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 x4 u40)
  exact h124 d x8 u37 u120

private theorem h1308 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (w 5 = .U) → (w 6 = .C) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h386 d x0 x6 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x2 x0 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z x5 u197
  have u37 : (¬ (w 9 = .A)) := fun z => h268 d x1 z u156
  exact h10 d u37 u38 x4 x3

private theorem h1309 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .C)) → (w 1 = .U) → (w 20 = .C) → (Compatible (w 19) (w 25)) → (w 0 = .G) → (w 3 = .U) → (w 24 = .G) → (w 23 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x2
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u78 : (¬ (w 19 = .U)) := fun z => h1293 d z x1 x2 x4 x5
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u34 : (¬ (w 8 = .U)) := fun z => h1302 d z u18 x2 x3 x5 x8
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z u18 x2
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x5 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1303 d z x0 u34 u18 x2 x5 x6 x7
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1306 d z u25 x0 u34 u39 u33 u21 u77 x1 x2 x3 x4 u85 x8)
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z u27
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z x0 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1308 d z u22 u27 u40 u39 u77 x2
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 u34 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x2 z)
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h317 d u27 u76 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d u18 z u148
  have u38 : (¬ (w 9 = .U)) := fun z => h335 d u29 z u173
  exact h10 d u37 u38 u39 u40

private theorem h1310 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (Compatible (w 19) (w 25)) → (w 0 = .G) → (w 3 = .U) → (w 24 = .G) → (¬ (w 1 = .G)) → (w 23 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x2 z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x2 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x0
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x0
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d x2 x0 z)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x3 u117
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 x5)
  have u78 : (¬ (w 19 = .U)) := fun z => h1293 d z u6 x0 x2 x3
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z u18 x0
  have u34 : (¬ (w 8 = .U)) := fun z => h1302 d z u18 x0 x1 x3 x7
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1309 d z u6 x0 x1 x2 x3 x4 x6 x7)
  have u35 : (¬ (w 8 = .C)) := fun z => h1177 d u23 z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h386 d u36 x0 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h173 d u11 u36 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h86 d x2 u75 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x1 x7
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z u77 u197
  have u37 : (¬ (w 9 = .A)) := fun z => h124 d u6 z u120
  exact h10 d u37 u38 u39 u40

private theorem h1311 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .C)) → (w 23 = .G) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u91 : (¬ (w 22 = .C)) := fun z => h1142 d z x1
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 x2
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x1 z
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 x2
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x3
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x2 z u15 u91 x3
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x3)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z u235
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u90 : (¬ (w 22 = .U)) := fun z => h1283 d z x0 x1 x2 x3
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 x2)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u3 : (¬ (w 0 = .C)) := fun z => h1284 d z u14 u89 u100 u8 x1 u235
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h932 d u15 z u3 x2 u90 u91 u16 u144)
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h883 d z u3 x2 u16 x0 u15 u2 u91 u144
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d u4 z
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h853 d u4 x0 u91 z u115)
  have u126 : (¬ (Compatible (w 1) (w 24))) := fun z => h661 d z u135
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h829 d u4 u91 x2 u99 z u15 u7 u3 u126 u127 u143 u144)
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z u102 u127
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u232 : (¬ (Compatible (w 19) (w 25))) := fun z => h1310 d u83 z u4 u14 u100 u8 x1 u235
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 u8)
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u77 : (¬ (w 19 = .A)) := fun z => h571 d z u102 u232
  have u78 : (¬ (w 19 = .U)) := fun z => h1293 d z u6 u83 u4 u14
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  exact h5 d u17 u18 u19 u20

private theorem h1312 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h1142 d z x0
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x0 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 x1
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 x1
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1311 d z x0 x1 x2)
  exact h1150 d u95 u100

private theorem h1313 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .C)) → (¬ (w 22 = .C)) → (¬ (w 23 = .G)) → (¬ (w 22 = .G)) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z x2 x0
  have u90 : (¬ (w 22 = .U)) := fun z => h1229 d z x2 x0
  exact h23 d u89 u90 x1 x3

private theorem h1314 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x4
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 x2 x3)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x3 x4
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x2 u96 x3)
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x3 z u15 x2 x4
  have u4 : (¬ (w 0 = .G)) := fun z => h906 d z x1 u96 x0 x2 u144
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1071 d z u4 u8 x3 x0 x2 x4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 x0 z)
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h186 d u12 u95 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 u123
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z u102 u127
  exact h2 d u5 u6 u7 u8

private theorem h1315 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (w 3 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x1 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x0 z)
  have u137 : (Compatible (w 3) (w 4)) := Classical.byContradiction (fun z => h192 d x1 x0 z)
  have u230 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h564 d u78 u85 z)
  exact h665 d u137 u230

private theorem h1317 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (w 1 = .U) → (w 0 = .C) → (Compatible (w 19) (w 25)) → (w 19 = .A) → (w 20 = .G) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x4 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h174 d u12 x0 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h385 d x0 x7 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h85 d x4 u76 z)
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x5 x8
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u37 : (¬ (w 9 = .A)) := fun z => h124 d x3 z u120
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z x6 u197
  exact h10 d u37 u38 x1 x2

private theorem h1320 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (¬ (w 5 = .C)) → (w 4 = .U) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h1093 d z x0
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h228 d x2 x0 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 x1 z)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  exact h353 d u31 x3 u177

private theorem h1321 {w : Sequence 26} (d : UniqueDesigns w target) : (w 15 = .G) → (Compatible (w 4) (w 17)) → (w 9 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x2 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x4
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x2 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u59 : (¬ (w 14 = .C)) := fun z => h1126 d z x0
  have u67 : (¬ (w 16 = .C)) := fun z => h1131 d x0 z
  have u193 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h417 d x2 x0 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u184 : (¬ (Compatible (w 8) (w 16))) := fun z => h670 d x3 x1 z u193 x5 x6
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d u57 z u59 u60)
  have u65 : (¬ (w 16 = .A)) := fun z => h380 d x4 z u184
  exact h56 d u58 u65

private theorem h1322 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .G) → (Compatible (w 4) (w 17)) → (w 9 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x2 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x4
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x2 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1119 d x0 z
  have u189 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h401 d x2 x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1123 d z u55
  have u214 : (¬ (Compatible (w 12) (w 17))) := fun z => h725 d u189 z
  have u181 : (¬ (Compatible (w 8) (w 12))) := fun z => h668 d x3 x1 z u189 x5 x6
  have u50 : (¬ (w 12 = .U)) := fun z => h500 d z u69 u214
  have u49 : (¬ (w 12 = .A)) := fun z => h368 d x4 z u181
  exact h13 d u49 u50 u51 u52

private theorem h1323 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 12) (w 14)) → (¬ (w 15 = .C)) → (Compatible (w 11) (w 18)) → (w 11 = .U) → (¬ (w 15 = .G)) → (Compatible (w 10) (w 19)) → (w 17 = .A) → (Compatible (w 9) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u207 : (¬ (Compatible (w 11) (w 15))) := fun z => h748 d z x0
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h739 d x7 x5 x2 x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h472 d x3 z u207
  have u62 : (¬ (w 15 = .U)) := fun z => h528 d z x6 u221
  exact h16 d u61 u62 x1 x4

private theorem h1324 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 12 = .C)) → (¬ (Compatible (w 12) (w 14))) → (w 11 = .U) → (Compatible (w 4) (w 17)) → (w 9 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x4 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x6
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x4 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u58 : (¬ (w 14 = .U)) := fun z => h1187 d x2 z
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z u58 u57
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x2 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h1121 d z u53
  have u49 : (¬ (w 12 = .A)) := fun z => h1117 d x2 z
  have u64 : (¬ (w 15 = .G)) := fun z => h1321 d z x3 x4 x5 x6 x7 x8
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d u49 u50 x0 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h490 d u52 z x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 u58 u59 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h58 d u60 z)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h413 d x4 u60 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h1041 d x2 u67 z x0
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x5 x3 z u192 x7 x8
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z u62 u63 u64)
  exact h376 d x6 u61 u183

private theorem h1325 {w : Sequence 26} (d : UniqueDesigns w target) : (w 11 = .U) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (Compatible (w 9) (w 20)) → (w 9 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u64 : (¬ (w 15 = .G)) := fun z => h1321 d z x1 x4 x5 x6 x7 x8
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x4 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x6
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x4 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x6 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h52 d x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1187 d x0 z
  have u209 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h480 d x0 u73 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z u58 u57
  have u211 : (¬ (Compatible (w 12) (w 14))) := fun z => h1323 d z u63 u209 x0 u64 x2 u69 x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h1324 d z u211 x0 x1 x4 x5 x6 x7 x8)
  have u59 : (¬ (w 14 = .C)) := fun z => h1221 d z u63 u51 u53 u42 x4
  have u60 : (¬ (w 14 = .G)) := fun z => h489 d u51 z u211
  exact h15 d u57 u58 u59 u60

private theorem h1326 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 14 = .U)) → (¬ (w 14 = .C)) → (Compatible (w 4) (w 17)) → (w 9 = .C) → (Compatible (w 3) (w 18)) → (w 8 = .U) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u64 : (¬ (w 15 = .G)) := fun z => h1321 d z x2 x3 x4 x5 x6 x7
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x3 z
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x5
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x3 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u57 : (¬ (w 14 = .A)) := fun z => h1224 d z u42
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z x0 u57
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d u57 x0 x1 z)
  have u192 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h413 d x3 u60 z)
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d u192 z
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x4 x2 z u192 x6 x7
  have u62 : (¬ (w 15 = .U)) := fun z => h528 d z u69 u221
  have u61 : (¬ (w 15 = .A)) := fun z => h376 d x5 z u183
  exact h16 d u61 u62 u63 u64

private theorem h1327 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 6 = .U) → (w 7 = .C) → (Compatible (w 19) (w 25)) → (w 20 = .G) → (w 3 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x4
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x4
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x5
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z x0
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h204 d x5 u73 z)
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h316 d x1 u73 z)
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u40 : (¬ (w 9 = .G)) := fun z => h337 d x2 z u173
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1014 d x0 u40 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d u39 z
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d u39 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h437 d u39 x4 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h1217 d u42 z
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h464 d u42 u77 z)
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h252 d u18 u69 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1321 d z u152 u39 u140 x0 x3 x6
  have u48 : (¬ (w 11 = .G)) := fun z => h1322 d z u152 u39 u140 x0 x3 x6
  have u46 : (¬ (w 11 = .U)) := fun z => h1325 d z u152 u205 u198 u39 u140 x0 x3 x6
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d u45 u46 z u48)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d u47 z
  have u59 : (¬ (w 14 = .C)) := fun z => h1194 d z u47
  have u51 : (¬ (w 12 = .C)) := fun z => h1122 d z u56
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h409 d u39 u56 z)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  have u49 : (¬ (w 12 = .A)) := fun z => h452 d u42 z u202
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d u49 z u51 u52)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1326 d z u59 u152 u39 u140 x0 x3 x6)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h1125 d u58 z
  have u62 : (¬ (w 15 = .U)) := fun z => h1129 d z u65
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h496 d u50 u65 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z u64)
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d u213 z
  exact h510 d u56 u63 u216

private theorem h1328 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (¬ (w 6 = .A)) → (w 1 = .U) → (w 0 = .C) → (Compatible (w 19) (w 25)) → (w 20 = .G) → (w 3 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x5
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x5
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x6
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1095 d x0 z
  have u36 : (¬ (w 8 = .G)) := fun z => h1016 d x0 z
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d x1 z u27 u28)
  have u34 : (¬ (w 8 = .U)) := fun z => h1327 d z u26 u31 x4 x5 x6 x7
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 u34
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 u34 z u36)
  exact h1317 d u35 u39 u40 x2 x3 x4 u77 x5 x7

private theorem h1329 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .C)) → (w 1 = .U) → (w 0 = .C) → (Compatible (w 19) (w 25)) → (w 20 = .G) → (w 3 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x2 z)
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x4
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x4
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x5
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x5 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1320 d z x0 u18 x4
  have u24 : (¬ (w 5 = .G)) := fun z => h1328 d z u25 x1 x2 x3 x4 x5 x6
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z x0 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1225 d u22 z
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h120 d x1 u29 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 u34
  have u35 : (¬ (w 8 = .C)) := fun z => h1317 d z u39 u40 x1 x2 x3 u77 x4 x6
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d x2 u36 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x4 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d u18 z u148
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z u39 u40)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h440 d u38 u85 z)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h335 d u29 u38 z)
  have u130 : (¬ (Compatible (w 2) (w 6))) := fun z => h630 d u108 u119 z u199 u228
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h966 d u75 u173 u25 u21 x0 z)
  exact h166 d u12 u27 u130

private theorem h1330 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .U)) → (Compatible (w 3) (w 6)) → (Compatible (w 7) (w 24)) → (¬ (w 8 = .C)) → (w 4 = .U) → (w 20 = .G) → (w 21 = .A) → (w 23 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z x4
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 x0
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 x0
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 x0 x3 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h394 d u36 x7 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x5 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h666 d x1 x2 u187 z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d x4 z u148
  have u38 : (¬ (w 9 = .U)) := fun z => h440 d z x6 u199
  exact h10 d u37 u38 u39 u40

private theorem h1331 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (Compatible (w 19) (w 25)) → (w 20 = .G) → (w 3 = .U) → (w 24 = .C) → (w 23 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x2
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x2
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x3
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x3 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d x0 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h285 d x0 x2 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h1177 d x0 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u178 : (Compatible (w 7) (w 24)) := Classical.byContradiction (fun z => h358 d u32 x4 z)
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u26 : (¬ (w 6 = .U)) := fun z => h320 d z u77 u169
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u138 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h196 d x3 u25 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1330 d z u138 u178 u35 u18 x2 u85 x5)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h1218 d z u34
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h295 d u25 u34 z)
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h204 d x3 u73 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u40 : (¬ (w 9 = .G)) := fun z => h269 d x0 z u156
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1014 d u34 u40 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d u39 z
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d u39 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h437 d u39 x2 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h48 d u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h1217 d u42 z
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h464 d u42 u77 z)
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h252 d u18 u69 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1321 d z u152 u39 u140 u34 x1 x6
  have u48 : (¬ (w 11 = .G)) := fun z => h1322 d z u152 u39 u140 u34 x1 x6
  have u46 : (¬ (w 11 = .U)) := fun z => h1325 d z u152 u205 u198 u39 u140 u34 x1 x6
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d u45 u46 z u48)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d u47 z
  have u59 : (¬ (w 14 = .C)) := fun z => h1194 d z u47
  have u51 : (¬ (w 12 = .C)) := fun z => h1122 d z u56
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h409 d u39 u56 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1326 d z u59 u152 u39 u140 u34 x1 x6)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h56 d u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h1125 d u58 z
  have u49 : (¬ (w 12 = .A)) := fun z => h452 d u42 z u202
  have u62 : (¬ (w 15 = .U)) := fun z => h1129 d z u65
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d u49 z u51 u52)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z u64)
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h496 d u50 u65 z)
  have u216 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h510 d u56 u63 z)
  exact h757 d u213 u216

private theorem h1333 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x4)
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x3 x4
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x2 u96 x3)
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x2 x3
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x2 x3
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x4
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x1 x2 x3)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x4
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u83 : (¬ (w 20 = .C)) := fun z => h1314 d z x1 x2 x3 x4
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h571 d u77 u102 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h1331 d z u232 u84 u14 u99 u95 u235
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h140 d x0 u89 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h1329 d u23 x0 z u232 u84 u14 u235
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h932 d u15 z u3 x3 x1 x2 u16 u144)
  exact h98 d u4 u95 u113

private theorem h1334 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 1 = .U)) → (w 3 = .U) → (w 24 = .C) → (¬ (w 1 = .G)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d x0 x3 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z x1 u7 x4)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h642 d u114 z x5
  exact h111 d u5 x2 u117

private theorem h1335 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x1 x2
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x1 x2
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x2 x3
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x1 u96 x2)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x3
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x2 z u15 x1 x3
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x3)
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h767 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x0 x1 x2)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h219 d z u102 u144
  have u81 : (¬ (w 20 = .A)) := fun z => h591 d z u102 u237
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u83 : (¬ (w 20 = .C)) := fun z => h1314 d z x0 x1 x2 x3
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h1333 d z x0 x1 x2 x3
  have u4 : (¬ (w 0 = .G)) := fun z => h1334 d z u6 u14 u99 u8 u235
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h932 d u15 u4 z x2 x0 x1 u16 u144)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 u84 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  exact h111 d u5 u14 u117

private theorem h1336 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (¬ (w 5 = .C)) → (w 4 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h1092 d z x0
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h227 d x2 x0 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 x1 z)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  exact h353 d u31 x3 u177

private theorem h1337 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (w 5 = .A) → (w 6 = .G) → (w 19 = .U) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h385 d x0 x6 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d x4 x0 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u37 : (¬ (w 9 = .A)) := fun z => h431 d z x5 u197
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d x3 z u156
  exact h10 d u37 u38 x1 x2

private theorem h1338 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (¬ (w 5 = .C)) → (w 4 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x2
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d x2 z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x2 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h1099 d x0 z
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 x1 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h1026 d u21 z
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 u34
  have u35 : (¬ (w 8 = .C)) := fun z => h1337 d z u39 u40 u21 x0 u78 x3
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x3 z)
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h318 d x0 u75 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d x2 z u148
  have u37 : (¬ (w 9 = .A)) := fun z => h336 d u30 z u173
  exact h10 d u37 u38 u39 u40

private theorem h1339 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (Compatible (w 1) (w 7)) → (w 5 = .A) → (w 6 = .C) → (w 20 = .G) → (w 0 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x7 z)
  have u130 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h166 d u12 x5 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x0 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d x7 x0 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x5 x0 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x6 z)
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h630 d u108 x3 u130 z u228
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u37 : (¬ (w 9 = .A)) := fun z => h439 d z x8 u199
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d x4 z u156
  exact h10 d u37 u38 x1 x2

private theorem h1340 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (¬ (w 5 = .C)) → (Compatible (w 19) (w 25)) → (¬ (w 5 = .U)) → (¬ (w 8 = .U)) → (w 20 = .G) → (w 1 = .A) → (w 0 = .C) → (w 21 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x7 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x3 x1 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h1026 d u21 z
  have u119 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h119 d x6 u30 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 x4
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 x4
  have u36 : (¬ (w 8 = .G)) := fun z => h1339 d z u39 u40 u119 u21 x0 x5 x7 x8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x4 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h174 d u12 u35 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h1174 d x0 u76 z x3
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h85 d x7 u76 z)
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x2 x9
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z u39 u40)
  exact h123 d x6 u38 u120

private theorem h1341 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (¬ (w 8 = .G)) → (Compatible (w 19) (w 25)) → (¬ (w 8 = .U)) → (w 19 = .U) → (w 20 = .G) → (w 1 = .A) → (w 0 = .C) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x8 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h1171 d z x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x4 z x2)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h385 d u35 x6 z)
  have u132 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h174 d u12 u35 z)
  have u110 : (Compatible (w 0) (w 18)) := Classical.byContradiction (fun z => h85 d x8 u76 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u120 : (¬ (Compatible (w 1) (w 9))) := fun z => h633 d u110 z u132 x3 x9
  have u37 : (¬ (w 9 = .A)) := fun z => h431 d z x5 u197
  have u38 : (¬ (w 9 = .U)) := fun z => h123 d x7 z u120
  exact h10 d u37 u38 x1 x0

private theorem h1342 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 7 = .C) → (w 6 = .A) → (¬ (w 8 = .U)) → False := by
  intro x0 x1 x2 x3
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1281 d x0 z x3)
  have u173 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h337 d x1 x0 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u168 : (¬ (Compatible (w 6) (w 18))) := fun z => h718 d z u173
  exact h315 d x2 u74 u168

private theorem h1347 {w : Sequence 26} (d : UniqueDesigns w target) : (w 14 = .A) → (¬ (w 15 = .G)) → (w 12 = .A) → (w 13 = .G) → False := by
  intro x0 x1 x2 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h55 d x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h1124 d x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h1128 d z u66
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h495 d x2 u66 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d u61 u62 z x1)
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d u213 z
  exact h510 d x3 u63 u216

private theorem h1349 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 9) (w 14)) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (w 17 = .U) → (Compatible (w 3) (w 18)) → (w 8 = .A) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u221 : (¬ (Compatible (w 15) (w 17))) := fun z => h731 d x0 z
  have u183 : (¬ (Compatible (w 8) (w 15))) := fun z => h669 d x5 x3 z x0 x7 x8
  have u61 : (¬ (w 15 = .A)) := fun z => h527 d z x4 u221
  have u62 : (¬ (w 15 = .U)) := fun z => h375 d x6 z u183
  exact h16 d u61 u62 x1 x2

private theorem h1350 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .A) → (¬ (w 11 = .C)) → (¬ (w 11 = .U)) → (w 17 = .U) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u54 : (¬ (w 13 = .U)) := fun z => h1120 d x0 z
  have u214 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h499 d x0 x3 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h51 d z u54
  have u189 : (¬ (Compatible (w 9) (w 11))) := fun z => h725 d z u214
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 x2 x1 z)
  exact h401 d x4 u48 u189

private theorem h1351 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .U) → (¬ (w 11 = .C)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 8 = .A) → (w 9 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x5 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x5 z
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u46 : (¬ (w 11 = .U)) := fun z => h1257 d z u41
  have u45 : (¬ (w 11 = .A)) := fun z => h1116 d z x0
  have u181 : (Compatible (w 8) (w 12)) := Classical.byContradiction (fun z => h367 d x4 x0 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d u45 u46 x1 z)
  have u189 : (¬ (Compatible (w 9) (w 11))) := fun z => h668 d x3 x2 u181 z x6 x7
  exact h401 d x5 u48 u189

private theorem h1352 {w : Sequence 26} (d : UniqueDesigns w target) : (w 12 = .G) → (Compatible (w 15) (w 17)) → (w 14 = .C) → (¬ (w 11 = .U)) → (Compatible (w 10) (w 19)) → (w 18 = .U) → (Compatible (w 9) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u47 : (¬ (w 11 = .C)) := fun z => h1194 d x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h1123 d x0 z
  have u211 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h490 d x0 x2 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h54 d z u55
  have u209 : (¬ (Compatible (w 11) (w 18))) := fun z => h739 d x6 x4 z u211 x1
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z x3 u47 u48)
  exact h479 d u45 x5 u209

private theorem h1353 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 14 = .A)) → (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (Compatible (w 3) (w 18)) → (w 8 = .A) → (Compatible (w 9) (w 20)) → (w 9 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x7 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x7 z
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z x5
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u58 : (¬ (w 14 = .U)) := fun z => h1275 d z u41
  have u46 : (¬ (w 11 = .U)) := fun z => h1257 d z u41
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d u41 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x5 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h1262 d z u58 x0
  have u192 : (¬ (Compatible (w 9) (w 14))) := fun z => h1349 d z u63 x1 x2 u70 x4 x5 x8 x9
  have u60 : (¬ (w 14 = .G)) := fun z => h413 d x7 z u192
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d x0 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h57 d u59 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h1194 d u59 z
  have u194 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h421 d x7 u68 z)
  have u204 : (¬ (Compatible (w 10) (w 15))) := fun z => h736 d u194 z
  have u62 : (¬ (w 15 = .U)) := fun z => h459 d u41 z u204
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d z u62 u63 x1)
  have u221 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h527 d u61 u70 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1350 d z u47 u46 u70 x7
  have u50 : (¬ (w 12 = .U)) := fun z => h1351 d z u47 x2 x4 x5 x7 x8 x9
  have u52 : (¬ (w 12 = .G)) := fun z => h1352 d z u221 u59 u46 x3 u74 x6
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d u49 u50 z u52)
  have u48 : (¬ (w 11 = .G)) := fun z => h1119 d z u51
  have u213 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h497 d u51 u68 z)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d z u46 u47 u48)
  have u216 : (¬ (Compatible (w 13) (w 15))) := fun z => h757 d u213 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h51 d u45 z)
  exact h508 d u54 u61 u216

private theorem h1354 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 11 = .C)) → (¬ (w 11 = .A)) → (Compatible (w 4) (w 17)) → (Compatible (w 3) (w 18)) → (w 8 = .A) → (w 9 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x5 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x5 z
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u46 : (¬ (w 11 = .U)) := fun z => h1257 d z u41
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d u41 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1350 d z x0 u46 u70 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h1351 d z x0 x2 x3 x4 x5 x6 x7
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d x1 u46 x0 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h54 d u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h1119 d u48 z
  have u52 : (¬ (w 12 = .G)) := fun z => h1123 d z u55
  exact h13 d u49 u50 u51 u52

private theorem h1355 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 15 = .G)) → (Compatible (w 4) (w 17)) → (Compatible (w 10) (w 19)) → (Compatible (w 3) (w 18)) → (w 8 = .A) → (Compatible (w 9) (w 20)) → (w 9 = .C) → (Compatible (w 19) (w 25)) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x6 z
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x6 z
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h1353 d z x0 x1 x2 x3 x4 x5 x6 x7 x8)
  have u45 : (¬ (w 11 = .A)) := fun z => h1216 d u57 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h1354 d z u45 x1 x3 x4 x6 x7 x8)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h53 d u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1118 d u47 z
  have u51 : (¬ (w 12 = .C)) := fun z => h1122 d z u56
  have u191 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h409 d x6 u56 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1347 d u57 x0 z u56
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d u49 z u51 u52)
  have u202 : (¬ (Compatible (w 10) (w 12))) := fun z => h730 d u191 z
  exact h451 d u41 u50 u202

private theorem h1356 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (Compatible (w 19) (w 25)) → (w 20 = .G) → (w 3 = .A) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x2
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x3
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x2
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h1106 d x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h1110 d x0 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h437 d x0 x2 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1248 d x0 z u34)
  have u43 : (¬ (w 10 = .C)) := fun z => h49 d z u72
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h1274 d z u33
  have u140 : (Compatible (w 3) (w 18)) := Classical.byContradiction (fun z => h203 d x3 u74 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d z u42 u43 u44)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h47 d u41 z)
  have u205 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h463 d u41 u78 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1275 d z u41
  have u152 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h251 d u17 u70 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1355 d z u152 u205 u140 u33 u198 x0 x1 x4)
  have u59 : (¬ (w 14 = .C)) := fun z => h1126 d z u64
  have u67 : (¬ (w 16 = .C)) := fun z => h1131 d u64 z
  have u193 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h417 d x0 u64 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h58 d z u67
  have u184 : (¬ (Compatible (w 8) (w 16))) := fun z => h670 d u140 u152 z u193 x1 x4
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d z u58 u59 u60)
  have u66 : (¬ (w 16 = .U)) := fun z => h379 d u33 z u184
  exact h55 d u57 u66

private theorem h1358 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 9 = .G) → (w 4 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d x2 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1095 d x0 z
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h353 d u31 x3 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1342 d x1 u31 z u34
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d u25 z u27 u28)
  exact h227 d x2 u26 u146

private theorem h1359 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (¬ (w 9 = .C)) → (w 4 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x2 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z x0
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1171 d x0 z x1)
  have u24 : (¬ (w 5 = .G)) := fun z => h1358 d z u40 x2 x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h285 d u23 x3 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h269 d u23 u40 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u25 : (¬ (w 6 = .A)) := fun z => h319 d z u78 u169
  have u26 : (¬ (w 6 = .U)) := fun z => h296 d z x0 u163
  exact h7 d u25 u26 u27 u28

private theorem h1360 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 18) (w 20)) → (Compatible (w 8) (w 23)) → (w 20 = .G) → (w 3 = .A) → (w 24 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x4
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x5
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x4
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u138 : (Compatible (w 3) (w 6)) := Classical.byContradiction (fun z => h195 d x5 x0 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1336 d x0 z u17 x4)
  have u178 : (¬ (Compatible (w 7) (w 24))) := fun z => h666 d u138 z x3 x1 x2
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  exact h358 d u32 x6 u178

private theorem h1361 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (w 4 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2
  have u23 : (¬ (w 5 = .C)) := fun z => h1094 d z x0
  exact h1338 d x0 u23 x1 x2

private theorem h1362 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → (Compatible (w 19) (w 25)) → (¬ (w 5 = .U)) → (¬ (w 8 = .U)) → (w 20 = .G) → (w 1 = .A) → (w 0 = .C) → (w 21 = .U) → (Compatible (w 20) (w 23)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x0 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1340 d x0 z x1 x2 x3 x4 x5 x6 x7 x8)
  exact h41 d u23 u32

private theorem h1363 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 1 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3 x4
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x4
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x4
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x4
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h1335 d z x2 x3 x4)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z u13
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u93 : (¬ (w 23 = .A)) := fun z => h1141 d u90 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x2 x3
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x2 x3
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x3 x4
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x2 u96 x3)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x3 z u15 x2 x4
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u83 : (¬ (w 20 = .C)) := fun z => h1165 d u12 u101 u96 z x3 u15 u93 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z x1 u7 u8)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d u13 z u83)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h572 d u78 u101 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1356 d z u232 u84 u13 u235
  have u33 : (¬ (w 8 = .A)) := fun z => h1359 d z u39 u17 u84
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h1341 d u40 u39 z u232 u34 u78 u84 u5 x0 u235)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z u36
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h394 d u36 u95 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 u84 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d u17 z u148
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h439 d u37 u86 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1360 d z u199 u228 u187 u84 u13 u99
  have u28 : (¬ (w 6 = .G)) := fun z => h1361 d z u17 u84
  have u27 : (¬ (w 6 = .C)) := fun z => h1362 d z u232 u22 u34 u84 u5 x0 u86 u235
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h1096 d u25 z
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h319 d u25 u78 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h39 d z u30
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  exact h285 d u23 u84 u160

private theorem h1364 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x3
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x3
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h1335 d z x1 x2 x3)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x2 x3
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x1 u96 x2)
  have u8 : (¬ (w 1 = .G)) := fun z => h1160 d x2 z u15 x1 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h1363 d z x0 x1 x2 x3
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d u4 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d u4 u95 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z x0 u7 u8)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  exact h139 d u5 u90 u124

private theorem h1365 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1 x2
  have u96 : (¬ (w 23 = .G)) := fun z => h1312 d z x1 x2
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x2
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x2)
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x2
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h687 d z x2
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x0 x1
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x0 x1
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x0 u96 x1)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h1335 d z x0 x1 x2)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u14 : (¬ (w 3 = .U)) := fun z => h220 d z u101 u144
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h1364 d z x0 x1 x2)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h112 d u6 u13 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h152 d u6 u101 z)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h642 d z u117 u235
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u4 : (¬ (w 0 = .G)) := fun z => h102 d z u99 u114
  have u12 : (¬ (w 2 = .G)) := fun z => h186 d z u95 u135
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z u4)
  exact h29 d u3 u12

private theorem h1366 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x1
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x1)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z u235
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x1
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x1
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1146 d x0 z
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1058 d x0 z x1)
  have u99 : (¬ (w 24 = .C)) := fun z => h1158 d z u104
  have u98 : (¬ (w 24 = .U)) := fun z => h1148 d u93 z
  have u86 : (¬ (w 21 = .U)) := fun z => h600 d z u93 u239
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h216 d z u97 u143
  exact h4 d u13 u14 u15 u16

private theorem h1367 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (Compatible (w 21) (w 24)) → False := by
  intro x0 x1
  have u91 : (¬ (w 22 = .C)) := fun z => h1366 d z x1
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h1365 d u91 z x1)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d u92 z
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x1)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z u235
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d x0 z u143
  have u94 : (¬ (w 23 = .U)) := fun z => h599 d u85 z u239
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z u99 u100)
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d u92 u94 z)
  exact h1148 d u93 u98

private theorem h1368 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 21) (w 24)) → False := by
  intro x0
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h960 d z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h1051 d z x0
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h1167 d z x0)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h679 d z u235
  have u15 : (¬ (w 3 = .C)) := fun z => h1232 d z x0
  have u91 : (¬ (w 22 = .C)) := fun z => h1366 d z x0
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h1365 d u91 z x0)
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d u92 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d u92 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d u92 z
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h1367 d z x0
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d z u14 u15 u16)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d u13 z u143
  have u93 : (¬ (w 23 = .A)) := fun z => h600 d u86 z u239
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  exact h1149 d u94 u97

private theorem h1369 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .A) → (¬ (w 5 = .U)) → (Compatible (w 4) (w 23)) → (w 19 = .U) → (w 20 = .G) → (Compatible (w 3) (w 24)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h1096 d x0 z
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h327 d x0 x6 z)
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h319 d x0 x3 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h39 d z u30
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h675 d x5 x2 u171 z
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u31 : (¬ (w 7 = .C)) := fun z => h353 d z x4 u177
  have u23 : (¬ (w 5 = .C)) := fun z => h285 d z x4 u160
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  exact h6 d u21 x1 u23 u24

private theorem h1370 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 5 = .C)) → (Compatible (w 4) (w 23)) → (w 4 = .A) → (w 20 = .G) → (Compatible (w 3) (w 24)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d x2 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x2
  have u25 : (¬ (w 6 = .A)) := fun z => h1369 d z u22 x1 u78 x3 x4 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h1361 d z x2 x3
  have u26 : (¬ (w 6 = .U)) := fun z => h1336 d z x0 x2 x3
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d u25 u26 z u28)
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z u27
  have u170 : (Compatible (w 6) (w 20)) := Classical.byContradiction (fun z => h325 d u27 x3 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 x0 u24)
  have u161 : (¬ (Compatible (w 5) (w 21))) := fun z => h674 d x4 x1 z u170
  exact h287 d u21 x5 u161

private theorem h1371 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → (Compatible (w 4) (w 23)) → (w 4 = .A) → (w 20 = .G) → (Compatible (w 3) (w 24)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x0 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1103 d x0 z
  have u40 : (¬ (w 9 = .G)) := fun z => h1115 d z u75
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x3 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d x4 x1 z u228
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d x2 z u148
  have u37 : (¬ (w 9 = .A)) := fun z => h439 d z x5 u199
  exact h10 d u37 u38 u39 u40

private theorem h1372 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 22 = .G) → False := by
  intro x0 x1
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x1 z
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d x1 z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x0
  have u97 : (¬ (w 24 = .A)) := fun z => h604 d u86 z u240
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h25 d u97 z u99 u100)
  have u93 : (¬ (w 23 = .A)) := fun z => h1148 d z u98
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h215 d x0 u98 z)
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x1 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h797 d x0 z u83)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h259 d u17 u94 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1370 d z u154 u17 u84 u143 u86)
  have u35 : (¬ (w 8 = .C)) := fun z => h1177 d u23 z
  have u36 : (¬ (w 8 = .G)) := fun z => h1371 d z u154 u17 u84 u143 u86
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z u34 u35 u36)
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h387 d u33 u86 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1359 d u33 z u17 u84)
  have u198 : (¬ (Compatible (w 9) (w 20))) := fun z => h676 d u143 u154 u186 z
  exact h437 d u39 u84 u198

private theorem h1374 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → (w 24 = .U) → (w 22 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u85 : (¬ (w 21 = .A)) := fun z => h603 d z x3 u240
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d x4 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x4 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  have u93 : (¬ (w 23 = .A)) := fun z => h1148 d z x3
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x4
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x4 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x0 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1231 d u96 u95 x0 z
  have u81 : (¬ (w 20 = .A)) := fun z => h583 d z u94 u235
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z u81 u13 u14)
  have u8 : (¬ (w 1 = .G)) := fun z => h1069 d z u4 u95 u103 x0 u82 x2 x1 u235
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 x4 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u1 : (¬ (w 0 = .A)) := fun z => h95 d z u94 u113
  have u9 : (¬ (w 2 = .A)) := fun z => h175 d z u82 u133
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z u3 u4)
  exact h28 d u2 u9

private theorem h1375 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → (w 22 = .G) → False := by
  intro x0 x1
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x0 z)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h222 d x0 u103 z)
  have u238 : (Compatible (w 21) (w 22)) := Classical.byContradiction (fun z => h597 d u87 x1 z)
  exact h685 d u144 u238

private theorem h1376 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .U) → (w 22 = .G) → False := by
  intro x0 x1
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x1
  have u85 : (¬ (w 21 = .A)) := fun z => h603 d z x0 u240
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1138 d z u88
  have u84 : (¬ (w 20 = .G)) := fun z => h1086 d u15 z
  exact h1374 d u15 u83 u84 x0 x1

private theorem h1377 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 21) (w 22)) → (w 3 = .C) → (w 22 = .G) → False := by
  intro x0 x1 x2
  have u84 : (¬ (w 20 = .G)) := fun z => h1086 d x1 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x1 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1138 d z u88
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x2 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x2
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x2 u94 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d x2 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1231 d u96 u95 x1 z
  have u82 : (¬ (w 20 = .U)) := fun z => h584 d z u93 u235
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x1 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1229 d z u96 u95
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 u95
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x2 z
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h685 d z x0
  have u236 : (¬ (Compatible (w 20) (w 24))) := fun z => h763 d z x0
  have u237 : (¬ (Compatible (w 20) (w 25))) := fun z => h765 d z x0
  have u104 : (¬ (w 25 = .G)) := fun z => h221 d x1 z u144
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u8 : (¬ (w 1 = .G)) := fun z => h1054 d z u93 u91 x1 u89 u81
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 x2 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h896 d u7 u90 u3 u100 u84 u88 u83 z u91 u236 u237)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  exact h96 d u2 u93 u113

private theorem h1378 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 22 = .G) → False := by
  intro x0 x1
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x1 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x1
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x1 u94 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1155 d z u103
  have u95 : (¬ (w 23 = .C)) := fun z => h1143 d x1 z
  have u89 : (¬ (w 22 = .A)) := fun z => h847 d z u96 u95
  have u4 : (¬ (w 0 = .G)) := fun z => h899 d x1 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h1086 d x0 z
  have u3 : (¬ (w 0 = .C)) := fun z => h841 d x0 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1231 d u96 u95 x0 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1138 d z u88
  have u82 : (¬ (w 20 = .U)) := fun z => h584 d z u93 u235
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h1377 d z x0 x1
  have u91 : (¬ (w 22 = .C)) := fun z => h598 d u88 z u238
  have u8 : (¬ (w 1 = .G)) := fun z => h1054 d z u93 u91 x0 u89 u81
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h852 d u4 u8 z u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h141 d u7 x1 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h137 d u7 u88 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z u81 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1379 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .C) → (w 22 = .G) → False := by
  intro x0 x1
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x1 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x1
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x1 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x1 u94 z)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h260 d u18 u93 z)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h437 d x0 u84 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1248 d x0 u33 z)
  have u186 : (¬ (Compatible (w 8) (w 21))) := fun z => h676 d u143 u154 z u198
  exact h388 d u34 u85 u186

private theorem h1380 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .C) → (w 8 = .U) → (w 22 = .G) → False := by
  intro x0 x1 x2
  have u39 : (¬ (w 9 = .C)) := fun z => h1379 d z x2
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d x1 z u39)
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x2
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x2 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x2
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x2 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d x0 z
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h285 d x0 u84 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h269 d x0 u40 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1098 d z u32
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u26 : (¬ (w 6 = .U)) := fun z => h320 d z u77 u169
  have u25 : (¬ (w 6 = .A)) := fun z => h295 d z x1 u163
  exact h7 d u25 u26 u27 u28

private theorem h1381 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 22 = .G) → False := by
  intro x0 x1
  have u39 : (¬ (w 9 = .C)) := fun z => h1379 d z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x1 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x1
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x1 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z x0
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d x0 z u39)
  have u35 : (¬ (w 8 = .C)) := fun z => h1102 d z u40
  have u23 : (¬ (w 5 = .C)) := fun z => h1380 d z x0 x1
  have u25 : (¬ (w 6 = .A)) := fun z => h1320 d z u23 u18 u84
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1095 d u24 z
  exact h980 d u33 u31 u25 u21 u27 u39 u35 u23

private theorem h1382 {w : Sequence 26} (d : UniqueDesigns w target) : (w 7 = .C) → (¬ (w 6 = .C)) → (¬ (w 6 = .A)) → (w 22 = .G) → False := by
  intro x0 x1 x2 x3
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x3 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x3 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x3
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x3 u94 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x3
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x3 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h260 d u18 u93 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z x0
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h353 d x0 u84 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d x2 z x1 u28)
  have u171 : (¬ (Compatible (w 6) (w 21))) := fun z => h675 d u143 u154 z u177
  exact h328 d u26 u85 u171

private theorem h1383 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .C)) → (w 8 = .C) → (w 22 = .G) → False := by
  intro x0 x1 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x2
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x2 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x2
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x2 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u34 : (¬ (w 8 = .U)) := fun z => h1381 d z x2
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1379 d z x2
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h385 d x1 u84 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z u77 u197
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z x1
  have u25 : (¬ (w 6 = .A)) := fun z => h1320 d z u23 u18 u84
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u31 : (¬ (w 7 = .C)) := fun z => h1382 d z x0 u25 x2
  have u24 : (¬ (w 5 = .G)) := fun z => h42 d z u31
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h268 d u22 u37 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 x0 z)
  exact h298 d u28 x1 u163

private theorem h1384 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .C) → (w 22 = .G) → False := by
  intro x0 x1
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x1 z
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x1 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x1
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x1 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u34 : (¬ (w 8 = .U)) := fun z => h1381 d z x1
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u39 : (¬ (w 9 = .C)) := fun z => h1379 d z x1
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x1 u94 z)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h260 d u18 u93 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d x0 z)
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h385 d x0 u84 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  have u38 : (¬ (w 9 = .U)) := fun z => h432 d z u77 u197
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1383 d z x0 x1)
  have u170 : (Compatible (w 6) (w 20)) := Classical.byContradiction (fun z => h325 d u27 u84 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1174 d u27 u76 u37 z)
  have u161 : (¬ (Compatible (w 5) (w 21))) := fun z => h674 d u143 u154 z u170
  exact h288 d u22 u85 u161

private theorem h1385 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .G) → False := by
  intro x0
  have u103 : (w 25 = .C) := Classical.byContradiction (fun z => h62 d x0 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h1147 d x0 z
  have u100 : (¬ (w 24 = .G)) := fun z => h1159 d z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h1372 d z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h1375 d z x0
  have u98 : (¬ (w 24 = .U)) := fun z => h1376 d z x0
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h25 d z u98 u99 u100)
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h1162 d x0 u94 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1378 d z x0
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d u13 z u15 u16)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h1085 d u14 z
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d u143 z
  have u83 : (¬ (w 20 = .C)) := fun z => h581 d z x0 u234
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h260 d u18 u93 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z u18
  have u39 : (¬ (w 9 = .C)) := fun z => h1379 d z x0
  have u34 : (¬ (w 8 = .U)) := fun z => h1381 d z x0
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u35 : (¬ (w 8 = .C)) := fun z => h1384 d z x0
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 u84 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d u143 u154 z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d u18 z u148
  have u38 : (¬ (w 9 = .U)) := fun z => h440 d z u85 u199
  exact h10 d u37 u38 u39 u40

private theorem h1386 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 24 = .G) → (w 25 = .U) → (w 21 = .A) → (¬ (w 20 = .C)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h1063 d x0 z x1 x2 x3 x5 x4)
  exact h1083 d u8 u11

private theorem h1387 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (w 3 = .U) → (¬ (w 20 = .C)) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x1 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d x1 z
  have u15 : (¬ (w 3 = .C)) := fun z => h1086 d z x3
  have u234 : (¬ (Compatible (w 20) (w 22))) := fun z => h678 d x0 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h679 d x0 z
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h680 d x0 z
  have u91 : (¬ (w 22 = .C)) := fun z => h582 d x3 z u234
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d x3 z u235
  have u90 : (¬ (w 22 = .U)) := fun z => h595 d u85 z u238
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d u96 z
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h1386 d z u100 u102 u85 x2 u15
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h902 d z u89 u4 u95 u2)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d u3 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d u3 u96 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 x3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  exact h111 d u5 x1 u117

private theorem h1388 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (Compatible (w 9) (w 21)) → (w 3 = .U) → (w 20 = .G) → (w 7 = .A) → (w 8 = .G) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d x5 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 x3 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d x0 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d x0 x3 z)
  have u108 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d x0 x5 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u130 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h166 d u12 x6 z)
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u119 : (¬ (Compatible (w 1) (w 7))) := fun z => h630 d u108 z u130 x1 u228
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x2 u117
  have u6 : (¬ (w 1 = .U)) := fun z => h120 d z x4 u119
  exact h2 d u5 u6 u7 u8

private theorem h1390 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .C) → (¬ (w 1 = .U)) → (w 0 = .G) → (¬ (w 1 = .G)) → (w 3 = .U) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z x0
  have u104 : (¬ (w 25 = .G)) := fun z => h1158 d x0 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1334 d x2 x1 x4 x0 x3 z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d x5 z u235
  exact h1313 d u95 u91 u96 u92

private theorem h1391 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .U) → (w 3 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x1 z)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d x0 z)
  have u238 : (Compatible (w 21) (w 22)) := Classical.byContradiction (fun z => h595 d u85 x0 z)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h220 d x1 u101 z)
  exact h685 d u144 u238

private theorem h1392 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (¬ (w 1 = .G)) → (w 3 = .U) → (¬ (w 20 = .C)) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z x2
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h1387 d z x2 x3 x4
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d x2 z u143
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x2 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  have u15 : (¬ (w 3 = .C)) := fun z => h1086 d z x4
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x0 x3 u15 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z u85 u123
  have u99 : (¬ (w 24 = .C)) := fun z => h1390 d z u6 x0 x1 x2 x4
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h1146 d z u100
  have u102 : (¬ (w 25 = .U)) := fun z => h1386 d x0 u100 z u85 x3 u15
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  exact h59 d u89 u102

private theorem h1393 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 0 = .G)) → (¬ (w 22 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .U)) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u87 : (¬ (w 21 = .C)) := fun z => h1139 d x5 z
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u15 : (¬ (w 3 = .C)) := fun z => h1086 d z x5
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z x2 x0 u92)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h932 d u15 x1 x3 u92 x2 x0 u16 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h902 d x3 u89 x1 z x4)
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h683 d u144 z
  exact h586 d x5 u95 u235

private theorem h1394 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 24 = .A)) → (¬ (w 24 = .U)) → False := by
  intro x0 x1 x2
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1146 d x0 z
  have u99 : (¬ (w 24 = .C)) := fun z => h1158 d z u104
  exact h25 d x1 x2 u99 u100

private theorem h1395 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (w 5 = .U) → (w 8 = .G) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x5 x2 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u37 : (¬ (w 9 = .A)) := fun z => h268 d x1 z u156
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x3 x4)
  have u17 : (¬ (w 4 = .A)) := fun z => h1244 d x1 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1179 d x2 z
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z x0
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h1089 d u18 z
  have u13 : (¬ (w 3 = .A)) := fun z => h1237 d u18 z
  have u82 : (¬ (w 20 = .U)) := fun z => h1132 d u77 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1308 d x2 x1 x5 x4 x3 u77 z
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d u82 u81 u13 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h440 d u38 u85 z)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h1387 d z u14 u83 x0
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d u14 z u143
  have u3 : (¬ (w 0 = .C)) := fun z => h1388 d z u199 u14 x0 u29 x2 x5
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u91 : (¬ (w 22 = .C)) := fun z => h1394 d z u97 u98
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1393 d u91 z u90 u3 u2 x0)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h1392 d u4 z u14 u83 x0)
  exact h1083 d u8 u11

private theorem h1396 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (w 5 = .U) → (w 8 = .G) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u17 : (¬ (w 4 = .A)) := fun z => h1244 d x1 z
  have u19 : (¬ (w 4 = .C)) := fun z => h1179 d x2 z
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x0
  have u77 : (¬ (w 19 = .A)) := fun z => h1308 d x2 x1 x5 x4 x3 z x0
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  exact h36 d u18 u77

private theorem h1397 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 9 = .U) → (¬ (w 4 = .A)) → (w 8 = .G) → (¬ (w 8 = .C)) → (¬ (w 8 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u19 : (¬ (w 4 = .C)) := fun z => h1179 d x3 z
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z x0
  have u20 : (¬ (w 4 = .G)) := fun z => h1017 d x1 x4 x3 x5 z x0
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  exact h5 d x2 u18 u19 u20

private theorem h1398 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (Compatible (w 8) (w 21)) → (w 3 = .G) → (w 4 = .G) → (Compatible (w 9) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d u87 z u240
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x0 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x0 u92
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d x2 u99 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x0 u96 u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h676 d u143 z x1 x4
  exact h262 d x3 u95 u154

private theorem h1399 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 8 = .G) → (¬ (w 8 = .C)) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (¬ (w 8 = .A)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x6 x1 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u19 : (¬ (w 4 = .C)) := fun z => h1179 d x1 z
  have u17 : (¬ (w 4 = .A)) := fun z => h1244 d x0 z
  have u37 : (¬ (w 9 = .A)) := fun z => h268 d x0 z u156
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x3 x4)
  have u84 : (¬ (w 20 = .G)) := fun z => h1395 d z x0 x1 x3 x4 x6
  have u83 : (¬ (w 20 = .C)) := fun z => h1396 d z x0 x1 x3 x4 x6
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u82 : (¬ (w 20 = .U)) := fun z => h1397 d z u38 u17 x1 x2 x5
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d z u82 u83 u84)
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z u81
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z u81
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h436 d u38 u81 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d u16 z
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h390 d x1 u87 z)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1398 d z u186 u16 u20 u198)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d u91 z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z u91
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1050 d z u91 u96 u16
  have u95 : (¬ (w 23 = .C)) := fun z => h1154 d z u104
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d u81 z u235
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u7 : (¬ (w 1 = .C)) := fun z => h949 d z u93 u81 u91 u16
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 u91 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z u81 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1400 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (¬ (w 4 = .U)) → (w 7 = .U) → (¬ (w 4 = .C)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x0
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h352 d x2 x0 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 x1 x3 z)
  exact h230 d u20 x4 u146

private theorem h1401 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (¬ (w 20 = .A)) → (w 9 = .A) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1091 d x0 z
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h1134 d u79 z
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d x1 z u83 u84)
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d x2 u82 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h390 d x3 u87 z)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1398 d z u186 u16 x0 u198)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d u91 z
  exact h1024 d u82 u91 u96 u16

private theorem h1402 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 3 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x1 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h604 d u86 z u240
  have u234 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h582 d x2 x0 z)
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h1394 d x0 u97 z)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h678 d z u234
  exact h215 d x1 u98 u143

private theorem h1403 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 24 = .C) → (Compatible (w 20) (w 23)) → (w 23 = .C) → (w 22 = .U) → (¬ (Compatible (w 3) (w 25))) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d x0 x3 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h102 d x0 x1 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h642 d u114 z x2
  exact h887 d x4 u117 u124 u7 u8 x6 x7 x5

private theorem h1404 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (Compatible (w 19) (w 25)) → (¬ (Compatible (w 3) (w 25))) → (w 3 = .A) → (w 20 = .G) → (¬ (w 3 = .C)) → (¬ (w 5 = .U)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h1402 d z x3 x4
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d x3 z x2
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x3 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h604 d u86 z u240
  have u87 : (¬ (w 21 = .C)) := fun z => h1139 d x4 z
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x3 z
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d x0 z
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d x4 x0 z)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u4 : (¬ (w 0 = .G)) := fun z => h1403 d z u99 u235 x0 u90 x2 u16 x5
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z u4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d u3 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 x4 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1362 d x8 x1 x6 x7 x4 z u3 u86 u235
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 u8)
  exact h112 d u6 x3 u117

private theorem h1405 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 23 = .G) → (w 22 = .U) → (¬ (Compatible (w 3) (w 25))) → (w 20 = .G) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u87 : (¬ (w 21 = .C)) := fun z => h1139 d x4 z
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d x0 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d x0 x4 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d x0 x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  exact h887 d x2 u117 u124 u7 u8 u16 x5 x3

private theorem h1406 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 3) (w 25))) → (w 3 = .A) → (w 20 = .G) → (¬ (w 3 = .C)) → (¬ (w 20 = .C)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h1402 d z x1 x2
  have u87 : (¬ (w 21 = .C)) := fun z => h1139 d x2 z
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x1 z
  have u102 : (¬ (w 25 = .U)) := fun z => h219 d x1 z x0
  have u89 : (¬ (w 22 = .A)) := fun z => h59 d z u102
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h572 d x5 u101 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1404 d z u232 x0 x1 x2 x3 x6 x7 x8
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u3 : (¬ (w 0 = .C)) := fun z => h1405 d z u96 u90 x0 x2 x3
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 u3 z)
  have u115 : (¬ (Compatible (w 0) (w 25))) := fun z => h883 d z u3 u92 u16 u95 x3 u2 u91 x0
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d u4 z
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 x4 x3 z)
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h853 d u4 u95 u91 z u115)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  exact h842 d x1 u123 u92 u7 u8 u91 u127 x0

private theorem h1407 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 25 = .A) → (w 23 = .G) → (w 21 = .U) → (¬ (w 3 = .C)) → (¬ (w 20 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d x0 x5 x4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h185 d u11 x2 z)
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z x3 u123
  have u6 : (¬ (w 1 = .U)) := fun z => h152 d z x1 u127
  exact h2 d u5 u6 u7 u8

private theorem h1408 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .C)) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z x1 x2
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x1 x2
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x3 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x3
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d x1 x2 x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1179 d u36 z
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h297 d x3 u36 z)
  have u156 : (¬ (Compatible (w 5) (w 9))) := fun z => h704 d z u163
  have u22 : (¬ (w 5 = .U)) := fun z => h1399 d z u36 x0 u39 u40 x1 x3
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1288 d u21 z
  have u38 : (¬ (w 9 = .U)) := fun z => h267 d u21 z u156
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u81 : (¬ (w 20 = .A)) := fun z => h1400 d z u18 u30 u19 x3
  have u20 : (¬ (w 4 = .G)) := fun z => h1401 d z u81 u37 u36
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1088 d u17 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1253 d x3 u17 z
  have u14 : (¬ (w 3 = .U)) := fun z => h1315 d u17 z
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z u82 u81
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 u82 u83 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d u82 u81 z u14)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1402 d z u13 u84
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h1406 d z u13 u84 u15 u83 u78 u22 x2 x3)
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h683 d u144 z
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h685 d u144 z
  have u95 : (¬ (w 23 = .C)) := fun z => h586 d u84 z u235
  have u89 : (¬ (w 22 = .A)) := fun z => h596 d u86 z u238
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1407 d z u101 u96 u86 u15 u83
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z u4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d u3 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 u84 z)
  have u119 : (¬ (Compatible (w 1) (w 7))) := fun z => h1339 d u36 u39 u40 z u21 x3 u84 u3 u86
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u5 : (¬ (w 1 = .A)) := fun z => h119 d z u30 u119
  have u6 : (¬ (w 1 = .U)) := fun z => h112 d z u13 u117
  exact h2 d u5 u6 u7 u8

private theorem h1409 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 1) (w 3)) → (Compatible (w 0) (w 24)) → (w 0 = .C) → (w 23 = .G) → (¬ (w 20 = .U)) → (¬ (w 20 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z x0
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h642 d x1 x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h89 d x2 z u111
  have u83 : (¬ (w 20 = .C)) := fun z => h585 d z x3 u235
  exact h21 d x5 x4 u83 u84

private theorem h1410 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 20 = .G) → (¬ (w 20 = .C)) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 22))) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → (¬ (w 4 = .G)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x1
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x0
  have u6 : (¬ (w 1 = .U)) := fun z => h112 d z x0 x3
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 x9)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 x5 x6)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u90 : (¬ (w 22 = .U)) := fun z => h139 d u5 z x4
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h1406 d z x0 x1 x7 x2 u78 u22 x10 x11)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x8 u92)
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h685 d u144 z
  exact h596 d u86 u89 u238

private theorem h1411 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 22))) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 22 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z x0
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x0 x1
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x5 u92)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z x3 x4)
  exact h140 d u6 u89 x2

private theorem h1412 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (w 23 = .G) → (¬ (w 20 = .U)) → (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → (¬ (w 4 = .G)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x3 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x3 u92
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x1 z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x2 x4
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d x0 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d x0 x1 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d x0 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h1409 d z u114 x0 x1 x2 x4
  have u14 : (¬ (w 3 = .U)) := fun z => h1411 d z u117 u124 u7 u8 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d x2 x4 z u14)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h112 d z u13 u117
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h135 d u5 u86 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u83 : (¬ (w 20 = .C)) := fun z => h178 d u12 z u133
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d x4 x2 u83 z)
  exact h1410 d u13 u84 u83 u117 u124 u7 u8 u15 x3 x5 x6 x7

private theorem h1413 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 0 = .G)) → (w 3 = .A) → (¬ (w 0 = .C)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x1 z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x1 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d u1 z x2 x0)
  have u90 : (¬ (w 22 = .U)) := fun z => h916 d z u2
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x5 u92)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h932 d x4 x0 x2 u92 u90 x5 x3 z)
  have u238 : (Compatible (w 21) (w 22)) := Classical.byContradiction (fun z => h596 d u86 u89 z)
  exact h685 d u144 u238

private theorem h1414 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (¬ (w 4 = .U)) → (¬ (w 4 = .G)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x0
  have u17 : (¬ (w 4 = .A)) := fun z => h1253 d x3 z x0
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  exact h5 d u17 x1 u19 x2

private theorem h1415 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 0 = .C)) → (w 23 = .G) → (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → (¬ (w 4 = .G)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x4 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x4 u92
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x2 z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u87 : (¬ (w 21 = .C)) := fun z => h605 d z u100 u240
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d z u87
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x0
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1413 d z x0 x1 u16 x3 x4)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d u4 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h185 d u11 x2 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u83 : (¬ (w 20 = .C)) := fun z => h1414 d z u18 x5 x6
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h798 d u4 u83 x3 z)
  have u101 : (¬ (w 25 = .A)) := fun z => h1407 d u4 z x2 u86 x3 u83
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u90 : (¬ (w 22 = .U)) := fun z => h60 d z u101
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h842 d x0 u123 u92 u7 u8 x4 u127 z)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x4 u92)
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h685 d u144 z
  exact h596 d u86 u89 u238

private theorem h1416 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .G) → (¬ (w 20 = .U)) → (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → (¬ (w 4 = .G)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x1 x3
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x2 u92
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x2 u92
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d x0 z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u3 : (¬ (w 0 = .C)) := fun z => h1412 d z x0 x1 x2 x3 x4 x5 x6
  have u13 : (¬ (w 3 = .A)) := fun z => h1415 d z u3 x0 u15 x2 x4 x6
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d x1 x3 u13 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x2 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h902 d u3 u89 z u95 u2)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d u4 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1386 d u4 u100 u102 u85 z u15)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h585 d u83 x0 z)
  have u232 : (¬ (Compatible (w 19) (w 25))) := fun z => h1310 d u83 z u4 u14 u100 u8 x0 u235
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h1414 d u83 z x4 x6)
  have u77 : (¬ (w 19 = .A)) := fun z => h571 d z u102 u232
  exact h36 d u18 u77

private theorem h1417 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 3 = .U) → (w 23 = .C) → (¬ (w 20 = .U)) → (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z x1
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x4 u92)
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x4 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x4 u92
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d x2 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d x0 x2 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h1411 d x1 z u124 u7 u8 x4)
  have u6 : (¬ (w 1 = .U)) := fun z => h140 d z u89 u124
  have u111 : (¬ (Compatible (w 0) (w 20))) := fun z => h634 d z u117
  have u84 : (¬ (w 20 = .G)) := fun z => h1390 d u99 u6 x0 u8 x1 z
  have u83 : (¬ (w 20 = .C)) := fun z => h90 d x0 z u111
  exact h21 d x5 x3 u83 u84

private theorem h1418 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .G) → (¬ (w 0 = .G)) → (w 3 = .U) → (w 23 = .C) → (¬ (w 22 = .C)) → (w 8 = .C) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z x2
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x4 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x2
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d x2 z
  have u20 : (¬ (w 4 = .G)) := fun z => h1019 d x5 z
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z x0
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1393 d x4 x1 u90 z u2 x0)
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d x0 x3 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1078 d u3 z
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h89 d u3 x0 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h571 d u77 u102 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h111 d z x2 u117
  have u6 : (¬ (w 1 = .U)) := fun z => h1317 d x5 x6 x7 z u3 u232 u77 x0 u235
  exact h2 d u5 u6 u7 u8

private theorem h1419 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (¬ (w 4 = .G)) → (w 18 = .G) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h317 d x5 x2 z)
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x5 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x5
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d x2 x0 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h1414 d x0 z x1 x5)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z u18
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d u18 z u148
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x3 x4)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  exact h335 d u29 u38 u173

private theorem h1420 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 20 = .G) → (w 23 = .C) → (¬ (w 20 = .U)) → (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → (w 8 = .C) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u4 : (¬ (w 0 = .G)) := fun z => h1417 d z x0 x2 x3 x4 x5
  exact h1418 d x1 u4 x0 x2 x4 x6 x7 x8

private theorem h1421 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .U)) → (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x3 x4
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z x3 x4
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1408 d z x3 x4 x5)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1019 d u35 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1419 d z u20 u76 u39 u40 x5
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x0 x2
  have u96 : (¬ (w 23 = .G)) := fun z => h1416 d z x0 x1 x2 u20 x4 x5
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x1 u96 u92)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d x2 x0 u83 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d u84 u95 z)
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h683 d z u235
  have u14 : (¬ (w 3 = .U)) := fun z => h1420 d z u84 u95 x0 x1 x2 u35 u39 u40
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d x0 x2 z u14)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z u13
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  exact h1406 d u144 u13 u84 u15 u83 u78 u22 x4 x5

private theorem h1422 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 20 = .A)) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1408 d z x2 x3 x4)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u168 : (Compatible (w 6) (w 18)) := Classical.byContradiction (fun z => h317 d x4 u76 z)
  have u173 : (¬ (Compatible (w 7) (w 9))) := fun z => h718 d u168 z
  have u20 : (¬ (w 4 = .G)) := fun z => h1019 d u35 z
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z x2 x3
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x2 x3
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x4
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x0 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x0 u92
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1421 d z x0 x1 x2 x3 x4)
  have u13 : (¬ (w 3 = .A)) := fun z => h1084 d z u82
  have u17 : (¬ (w 4 = .A)) := fun z => h1088 d z u82
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z u82
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d u19 z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h1226 d x4 z u24 u80 u82)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h335 d u29 z u173
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h389 d u35 u88 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h435 d u37 u82 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 x0 z u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h676 d u143 z u186 u198
  exact h261 d u19 u96 u154

private theorem h1423 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .C) → (w 22 = .C) → False := by
  intro x0 x1
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x1 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d x0 z)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h221 d x0 u104 z)
  have u238 : (Compatible (w 21) (w 22)) := Classical.byContradiction (fun z => h598 d u88 x1 z)
  exact h685 d u144 u238

private theorem h1424 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (w 22 = .C) → (¬ (w 20 = .A)) → False := by
  intro x0 x1 x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h1423 d z x2
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d x2 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h918 d z x3 x1 x0)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d x1 x0 u15 z)
  exact h1024 d u82 x2 u96 u16

private theorem h1425 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (w 22 = .C) → (¬ (w 20 = .A)) → (¬ (w 20 = .C)) → False := by
  intro x0 x1 x2 x3
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h1137 d z u85
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d x2 u82 x3 z)
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h1394 d x1 z u98)
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h1387 d z x0 x3 u84
  exact h216 d x0 u97 u143

private theorem h1426 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 20 = .A)) → (¬ (w 20 = .C)) → False := by
  intro x0 x1 x2
  have u14 : (¬ (w 3 = .U)) := fun z => h1425 d z x0 x1 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1424 d u14 z x0 x1)
  have u84 : (¬ (w 20 = .G)) := fun z => h1402 d x0 u13 z
  exact h797 d u13 u84 x2

private theorem h1427 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .A)) → (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x1 x2
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z x1 x2
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1408 d z x1 x2 x3)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1019 d u35 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1419 d z u20 u76 u39 u40 x3
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1422 d z x0 x1 x2 x3)
  exact h1426 d u91 x0 u83

private theorem h1428 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z x0 x1
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1408 d z x0 x1 x2)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1019 d u35 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h1427 d z x0 x1 x2)
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z u81
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z u81
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z u81
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d u81 z
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d u19 z
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h321 d x2 u80 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h1423 d u15 z
  have u22 : (¬ (w 5 = .U)) := fun z => h284 d z u81 u160
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h389 d u35 u88 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u37 : (¬ (w 9 = .A)) := fun z => h1174 d x2 u76 z u22
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z u39 u40)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h436 d u38 u81 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h676 d u143 z u186 u198
  exact h261 d u19 u96 u154

private theorem h1429 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (Compatible (w 9) (w 21)) → (w 3 = .G) → (w 4 = .G) → (Compatible (w 18) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d x2 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d u87 z u240
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x0 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x0 u92
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h25 d u97 u98 z u100)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d x2 u99 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x0 u96 u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h677 d u143 z x1 x4
  exact h262 d x3 u95 u154

private theorem h1430 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → (w 8 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x2 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u17 : (¬ (w 4 = .A)) := fun z => h1244 d u22 z
  have u18 : (¬ (w 4 = .U)) := fun z => h1292 d x1 z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x0
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x0 z
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 x0 z)
  have u160 : (Compatible (w 5) (w 20)) := Classical.byContradiction (fun z => h284 d u22 x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u169 : (¬ (Compatible (w 6) (w 19))) := fun z => h713 d u160 z
  have u80 : (¬ (w 19 = .G)) := fun z => h321 d x2 z u169
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d u20 z u148
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1171 d x1 z u39)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d u16 z
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h442 d u40 u87 z)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1429 d z u199 u16 u20 u228)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d u91 z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z u91
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1050 d z u91 u96 u16
  have u95 : (¬ (w 23 = .C)) := fun z => h1154 d z u104
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d x0 z u235
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u7 : (¬ (w 1 = .C)) := fun z => h949 d z u93 x0 u91 u16
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 u91 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z x0 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1431 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (¬ (w 4 = .U)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x0
  exact h1414 d x0 x1 u20 x2

private theorem h1432 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 8 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1430 d z x1 x2
  have u18 : (¬ (w 4 = .U)) := fun z => h1292 d x1 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1431 d z u18 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h1426 d z u81 u83
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x2 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h1090 d x0 z
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d x0 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h351 d u29 u82 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h329 d x2 u88 z)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h675 d u143 z u171 u177
  exact h261 d x0 u96 u154

private theorem h1433 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 6 = .C) → False := by
  intro x0 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x1 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x1
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z x0
  have u18 : (¬ (w 4 = .U)) := fun z => h1292 d x0 z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1244 d u22 z
  have u81 : (¬ (w 20 = .A)) := fun z => h1430 d z x0 x1
  have u83 : (¬ (w 20 = .C)) := fun z => h1431 d z u18 x1
  have u19 : (¬ (w 4 = .C)) := fun z => h1432 d z x0 x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h230 d u20 x1 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h1134 d u79 z
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  exact h351 d u29 u82 u177

private theorem h1434 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (¬ (w 20 = .A)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x2 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x2
  have u33 : (¬ (w 8 = .A)) := fun z => h1433 d z x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1428 d u33 z x2)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u18 : (¬ (w 4 = .U)) := fun z => h1288 d u21 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1431 d z u18 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h1426 d z x1 u83
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d u34 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h1113 d z u73
  have u37 : (¬ (w 9 = .A)) := fun z => h1101 d u34 z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h1134 d u79 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d x1 z u83 u84)
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h555 d u73 u82 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x0 z u148
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h1429 d u91 z u16 x0 u228
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d u37 u38 u39 z)
  exact h442 d u40 u87 u199

private theorem h1435 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .A)) → (w 6 = .C) → False := by
  intro x0 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x1 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x1
  have u33 : (¬ (w 8 = .A)) := fun z => h1433 d z x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1428 d u33 z x1)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u18 : (¬ (w 4 = .U)) := fun z => h1288 d u21 z
  have u83 : (¬ (w 20 = .C)) := fun z => h1431 d z u18 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h1236 d z u34
  have u20 : (¬ (w 4 = .G)) := fun z => h1434 d z x0 x1
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d u19 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h1090 d u19 z
  have u82 : (¬ (w 20 = .U)) := fun z => h1226 d x1 u22 u24 u80 z
  exact h21 d x0 u82 u83 u84

private theorem h1436 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .C) → False := by
  intro x0
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u24 : (¬ (w 5 = .G)) := fun z => h1095 d z x0
  have u32 : (¬ (w 7 = .G)) := fun z => h1098 d x0 z
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u33 : (¬ (w 8 = .A)) := fun z => h1433 d z x0
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1428 d u33 z x0)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1288 d u21 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h1435 d z x0)
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z u81
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d u81 z
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h352 d u30 u81 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1400 d u81 u18 u30 z x0)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d u19 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h1423 d u15 z
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h329 d x0 u88 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h675 d u143 z u171 u177
  exact h261 d u19 u96 u154

private theorem h1437 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (w 5 = .C) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d x1 z
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x3 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d x2 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u91 : (¬ (w 22 = .C)) := fun z => h1423 d u15 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h261 d x2 u96 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u161 : (Compatible (w 5) (w 21)) := Classical.byContradiction (fun z => h289 d x1 u88 z)
  have u170 : (¬ (Compatible (w 6) (w 20))) := fun z => h674 d u143 u154 u161 z
  have u26 : (¬ (w 6 = .U)) := fun z => h324 d z x3 u170
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u148 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h237 d x2 x0 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h269 d x1 x0 z)
  have u228 : (¬ (Compatible (w 18) (w 20))) := fun z => h699 d u148 z
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u74 : (¬ (w 18 = .U)) := fun z => h556 d z x3 u228
  have u34 : (¬ (w 8 = .U)) := fun z => h295 d u25 z u163
  have u33 : (¬ (w 8 = .A)) := fun z => h43 d z u74
  exact h1281 d x0 u33 u34

private theorem h1438 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (¬ (w 9 = .G)) → (w 19 = .G) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h384 d x0 x3 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1014 d x0 x1 z)
  have u197 : (¬ (Compatible (w 9) (w 19))) := fun z => h722 d u185 z
  exact h433 d u39 x2 u197

private theorem h1439 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .A) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x2 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d x1 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u91 : (¬ (w 22 = .C)) := fun z => h1423 d u15 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h261 d x1 u96 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d x0 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1181 d x0 z x1 x2)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 x2 z)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h441 d u39 u88 z)
  exact h677 d u143 u154 u199 u228

private theorem h1440 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .U)) → (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u33 : (¬ (w 8 = .A)) := fun z => h1439 d z x1 x2
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x2 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d x1 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u91 : (¬ (w 22 = .C)) := fun z => h1423 d u15 z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z u91 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z u91 u92
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h33 d u15 z)
  have u99 : (¬ (w 24 = .C)) := fun z => h606 d u88 z u240
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h25 d u97 u98 u99 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1150 d z u100
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h261 d x1 u96 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h217 d u15 u100 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1175 d z u27 x1 x2
  have u36 : (¬ (w 8 = .G)) := fun z => h1179 d z x1
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z x1
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 x0
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x0 z u36)
  have u39 : (¬ (w 9 = .C)) := fun z => h1248 d z u33 x0
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z u35
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h389 d u35 u88 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u198 : (¬ (Compatible (w 9) (w 20))) := fun z => h676 d u143 u154 u186 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d u22 z
  have u38 : (¬ (w 9 = .U)) := fun z => h436 d z x2 u198
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h268 d u22 u37 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d u28 u35 z)
  exact h704 d u156 u163

private theorem h1441 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .C) → (w 20 = .A) → False := by
  intro x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h37 d x0 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1178 d z x0
  have u21 : (¬ (w 5 = .A)) := fun z => h1175 d z u27 x0 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1440 d z x0 x1)
  have u22 : (¬ (w 5 = .U)) := fun z => h1225 d z u34
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1438 d u34 z u80 x1)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  exact h1437 d u40 u23 x0 x1

private theorem h1442 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (w 5 = .A) → (w 20 = .A) → False := by
  intro x0 x1 x2
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x2 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x2
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z x2
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x2
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u19 : (¬ (w 4 = .C)) := fun z => h1441 d z x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d x1 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d x1 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h330 d u28 u87 z)
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h352 d u30 x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d u16 z
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h679 d x0 z
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h681 d x0 z
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h675 d x0 z u171 u177
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d x2 z u235
  have u96 : (¬ (w 23 = .G)) := fun z => h601 d u87 z u239
  have u95 : (¬ (w 23 = .C)) := fun z => h262 d u20 z u154
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1313 d u95 z u96 u92)
  have u7 : (¬ (w 1 = .C)) := fun z => h949 d z u93 x2 u91 u16
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z u91
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 u91 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z x2 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1443 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (¬ (w 23 = .C)) → (w 20 = .A) → False := by
  intro x0 x1 x2
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x2 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x2
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z x2
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x2
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u19 : (¬ (w 4 = .C)) := fun z => h1441 d z x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h796 d u16 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d x0 z
  have u3 : (¬ (w 0 = .C)) := fun z => h869 d z x0
  have u235 : (¬ (Compatible (w 20) (w 23))) := fun z => h1050 d z x0 u96 u16
  have u94 : (¬ (w 23 = .U)) := fun z => h583 d x2 z u235
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 x1 u96)
  have u7 : (¬ (w 1 = .C)) := fun z => h949 d z u93 x2 x0 u16
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h852 d u4 z u7 u3)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h142 d u8 x0 z)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h138 d u8 u87 z)
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u2 : (¬ (w 0 = .U)) := fun z => h96 d z u93 u113
  have u10 : (¬ (w 2 = .U)) := fun z => h176 d z x2 u133
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d z u2 u3 u4)
  exact h27 d u1 u10

private theorem h1444 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 24 = .C)) → (¬ (w 24 = .G)) → False := by
  intro x0 x1 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u97 : (¬ (w 24 = .A)) := fun z => h1233 d z x0 u92
  have u98 : (¬ (w 24 = .U)) := fun z => h1234 d z x0 u92
  exact h25 d u97 u98 x1 x2

private theorem h1445 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 20 = .A) → False := by
  intro x0 x1
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1443 d x0 z x1)
  exact h1154 d u95 u104

private theorem h1446 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → (w 20 = .A) → False := by
  intro x0 x1
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z x1
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x1
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u19 : (¬ (w 4 = .C)) := fun z => h1441 d z x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z u20
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d u20 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1025 d z u27 u79 x1
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x1 z
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d u87 z u240
  have u91 : (¬ (w 22 = .C)) := fun z => h1445 d z x1
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d u16 u99 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1442 d u143 z x1
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1016 d u24 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h262 d u20 u95 z)
  have u161 : (Compatible (w 5) (w 21)) := Classical.byContradiction (fun z => h290 d u24 u87 z)
  have u170 : (¬ (Compatible (w 6) (w 20))) := fun z => h674 d u143 u154 u161 z
  have u26 : (¬ (w 6 = .U)) := fun z => h324 d z x1 u170
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z u20
  have u40 : (¬ (w 9 = .G)) := fun z => h1048 d z x0 u35 u79 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d x0 z u35 u36)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1014 d u34 u40 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h295 d u25 u34 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h270 d u24 u39 z)
  exact h704 d u156 u163

private theorem h1447 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .A) → False := by
  intro x0
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u14 : (¬ (w 3 = .U)) := fun z => h1085 d z x0
  have u18 : (¬ (w 4 = .U)) := fun z => h1089 d z x0
  have u78 : (¬ (w 19 = .U)) := fun z => h1133 d z x0
  have u86 : (¬ (w 21 = .U)) := fun z => h1136 d x0 z
  have u17 : (¬ (w 4 = .A)) := fun z => h35 d z u78
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d z u86
  have u19 : (¬ (w 4 = .C)) := fun z => h1441 d z x0
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d u17 u18 u19 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d u20 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h34 d u16 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d u87 z u240
  have u91 : (¬ (w 22 = .C)) := fun z => h1445 d z x0
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d u16 u99 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h262 d u20 u95 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1446 d z x0)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h43 d u33 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h556 d u74 x0 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d u143 u154 z u228
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d u20 z u148
  have u40 : (¬ (w 9 = .G)) := fun z => h442 d z u87 u199
  exact h1171 d u33 u40 u39

private theorem h1448 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → (w 4 = .G) → (w 21 = .C) → False := by
  intro x0 x1 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x2 z u240
  have u83 : (¬ (w 20 = .C)) := fun z => h1091 d x1 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1426 d z u81 u83
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x2
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d x1 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d u16 u99 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h262 d x1 u95 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h555 d u73 u82 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d u143 u154 z u228
  have u39 : (¬ (w 9 = .C)) := fun z => h238 d x1 z u148
  have u40 : (¬ (w 9 = .G)) := fun z => h442 d z x2 u199
  exact h1014 d x0 u40 u39

private theorem h1449 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → (w 4 = .G) → (w 21 = .C) → False := by
  intro x0 x1 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u34 : (¬ (w 8 = .U)) := fun z => h1448 d z x1 x2
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x2 z u240
  have u83 : (¬ (w 20 = .C)) := fun z => h1091 d x1 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1426 d z u81 u83
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x2
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d x1 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d u16 u99 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h262 d x1 u95 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h1019 d z x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h42 d x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1016 d x0 z
  have u161 : (Compatible (w 5) (w 21)) := Classical.byContradiction (fun z => h290 d x0 x2 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1099 d z u31
  have u170 : (¬ (Compatible (w 6) (w 20))) := fun z => h674 d u143 u154 u161 z
  have u25 : (¬ (w 6 = .A)) := fun z => h323 d z u82 u170
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d z u34 u35 u36)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h981 d u33 z u79 u82)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h296 d u26 u33 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h270 d x0 u39 z)
  exact h704 d u156 u163

private theorem h1450 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → (w 21 = .C) → False := by
  intro x0 x1
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x1 z u240
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h38 d x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1091 d x0 z
  have u23 : (¬ (w 5 = .C)) := fun z => h979 d z x0
  have u15 : (¬ (w 3 = .C)) := fun z => h1169 d x0 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1426 d z u81 u83
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d u81 z u83 u84)
  have u13 : (¬ (w 3 = .A)) := fun z => h797 d z u84 u83
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d u82 z
  have u21 : (¬ (w 5 = .A)) := fun z => h976 d z u27 u79 u82
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d u13 u14 u15 z)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h262 d x0 u95 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h218 d u16 u99 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1449 d z x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d u22 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d u22 z
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h351 d u29 u82 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u171 : (¬ (Compatible (w 6) (w 21))) := fun z => h675 d u143 u154 z u177
  exact h330 d u28 x1 u171

private theorem h1451 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .U) → (w 21 = .C) → False := by
  intro x0 x1
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u20 : (¬ (w 4 = .G)) := fun z => h1450 d z x1
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x1 z u240
  have u13 : (¬ (w 3 = .A)) := fun z => h1084 d z x0
  have u17 : (¬ (w 4 = .A)) := fun z => h1088 d z x0
  have u77 : (¬ (w 19 = .A)) := fun z => h1132 d z x0
  have u85 : (¬ (w 21 = .A)) := fun z => h1137 d x0 z
  have u18 : (¬ (w 4 = .U)) := fun z => h36 d z u77
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d z u85
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d u17 u18 z u20)
  have u91 : (¬ (w 22 = .C)) := fun z => h1424 d u14 u13 z u81
  have u16 : (¬ (w 3 = .G)) := fun z => h1023 d u19 z
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d u13 u14 z u16)
  have u88 : (¬ (w 21 = .G)) := fun z => h606 d z u99 u240
  exact h33 d u15 u88

private theorem h1452 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → (w 21 = .A) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d x0 z
  have u161 : (Compatible (w 5) (w 21)) := Classical.byContradiction (fun z => h288 d x0 x1 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u170 : (¬ (Compatible (w 6) (w 20))) := fun z => h674 d x3 x2 u161 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  exact h326 d u28 x4 u170

private theorem h1453 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 6 = .A)) → (w 19 = .A) → (w 21 = .A) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u22 : (¬ (w 5 = .U)) := fun z => h1452 d z x2 x3 x4 x5
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1304 d u22 u27 x0 z x1 x5)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h354 d u32 x5 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d x0 z u27 u28)
  have u171 : (¬ (Compatible (w 6) (w 21))) := fun z => h675 d x4 x3 z u177
  exact h328 d u26 x2 u171

private theorem h1454 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .U)) → (w 4 = .U) → (w 21 = .A) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u22 : (¬ (w 5 = .U)) := fun z => h1452 d z x2 x3 x4 x5
  have u21 : (¬ (w 5 = .A)) := fun z => h1288 d z x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d x1 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1453 d z u77 x2 x3 x4 x5)
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h228 d x1 u25 z)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u32 : (¬ (w 7 = .G)) := fun z => h354 d z x5 u177
  have u23 : (¬ (w 5 = .C)) := fun z => h41 d z u32
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d u21 u22 u23 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1016 d u24 z
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z x1 x5
  have u33 : (¬ (w 8 = .A)) := fun z => h1292 d z x1
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 x0
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 x0 z u36)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h45 d u35 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h558 d u76 x5 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d x4 x3 z u228
  have u37 : (¬ (w 9 = .A)) := fun z => h236 d x1 z u148
  have u38 : (¬ (w 9 = .U)) := fun z => h440 d z x2 u199
  exact h10 d u37 u38 u39 u40

private theorem h1455 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x3
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u20 : (¬ (w 4 = .G)) := fun z => h1450 d z x3
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d x0 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z x0
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z u18 u83
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1454 d z u18 u85 x1 x2 u83)
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h388 d u34 u85 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d u34 z u39)
  have u198 : (¬ (Compatible (w 9) (w 20))) := fun z => h676 d x2 x1 u186 z
  exact h438 d u40 u83 u198

private theorem h1456 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → (¬ (w 8 = .U)) → (w 21 = .U) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u198 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h438 d x0 x5 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1281 d x0 z x1)
  have u186 : (¬ (Compatible (w 8) (w 21))) := fun z => h676 d x4 x3 z u198
  exact h387 d u33 x2 u186

private theorem h1457 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 18) (w 20)) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → (w 4 = .A) → (w 21 = .U) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z x0
  have u199 : (¬ (Compatible (w 9) (w 21))) := fun z => h677 d x6 x5 z x0
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d x3 z u148
  have u37 : (¬ (w 9 = .A)) := fun z => h439 d z x4 u199
  exact h10 d u37 u38 x2 x1

private theorem h1458 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .U) → (¬ (w 5 = .G)) → (w 4 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h1092 d z x0
  have u146 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h227 d x2 x0 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z x1)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h693 d u146 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  exact h354 d u32 x3 u177

private theorem h1459 {w : Sequence 26} (d : UniqueDesigns w target) : (w 6 = .G) → (¬ (w 5 = .G)) → (¬ (w 5 = .U)) → (w 21 = .U) → (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u23 : (¬ (w 5 = .C)) := fun z => h1094 d z x0
  have u170 : (Compatible (w 6) (w 20)) := Classical.byContradiction (fun z => h326 d x0 x6 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z x2 u23 x1)
  have u161 : (¬ (Compatible (w 5) (w 21))) := fun z => h674 d x5 x4 z u170
  exact h287 d u21 x3 u161

private theorem h1460 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 4) (w 23)) → (Compatible (w 3) (w 24)) → (w 21 = .C) → False := by
  intro x0 x1 x2
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x2
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u20 : (¬ (w 4 = .G)) := fun z => h1450 d z x2
  have u14 : (¬ (w 3 = .U)) := fun z => h1455 d z x0 x1 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d u82 u81 z u14)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z u13
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u39 : (¬ (w 9 = .C)) := fun z => h1279 d z u17 u83
  have u40 : (¬ (w 9 = .G)) := fun z => h1456 d z u34 u86 x0 x1 u83
  have u33 : (¬ (w 8 = .A)) := fun z => h1171 d z u40 u39
  have u228 : (¬ (Compatible (w 18) (w 20))) := fun z => h1457 d z u40 u39 u17 u86 x0 x1
  have u76 : (¬ (w 18 = .G)) := fun z => h558 d z u83 u228
  have u35 : (¬ (w 8 = .C)) := fun z => h45 d z u76
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z u36
  have u26 : (¬ (w 6 = .U)) := fun z => h1458 d z u24 u17 u83
  have u28 : (¬ (w 6 = .G)) := fun z => h1459 d z u24 u22 u86 x0 x1 u83
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h327 d u25 u86 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1287 d u25 u22 z u78 u83)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h675 d x1 x0 u171 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  exact h354 d u32 u83 u177

private theorem h1461 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .G) → (¬ (w 0 = .U)) → (¬ (w 0 = .A)) → False := by
  intro x0 x1 x2
  have u3 : (¬ (w 0 = .C)) := fun z => h1078 d z x0
  have u11 : (¬ (w 2 = .C)) := fun z => h1083 d x0 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d x2 x1 u3 z)
  exact h30 d u4 u11

private theorem h1462 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .G) → (w 22 = .U) → (w 23 = .C) → (w 3 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x3 z
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d x1 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u7 : (¬ (w 1 = .C)) := fun z => h1079 d x0 z
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h98 d x0 x2 z)
  have u111 : (Compatible (w 0) (w 20)) := Classical.byContradiction (fun z => h90 d x0 x4 z)
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h634 d u111 z
  have u5 : (¬ (w 1 = .A)) := fun z => h139 d z x1 u124
  have u6 : (¬ (w 1 = .U)) := fun z => h112 d z x3 u117
  exact h2 d u5 u6 u7 u8

private theorem h1463 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → (Compatible (w 3) (w 24)) → (w 21 = .C) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h1460 d z x1 x2
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h681 d x1 z
  have u96 : (¬ (w 23 = .G)) := fun z => h601 d x2 z u239
  have u238 : (¬ (Compatible (w 21) (w 22))) := fun z => h680 d x1 z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x2
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u16 : (¬ (w 3 = .G)) := fun z => h1087 d z u83
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z u82 u81
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x2 z u240
  have u14 : (¬ (w 3 = .U)) := fun z => h1315 d x0 z
  have u94 : (¬ (w 23 = .U)) := fun z => h259 d x0 z u154
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d u82 u81 z u14)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u89 : (¬ (w 22 = .A)) := fun z => h596 d u86 z u238
  have u93 : (¬ (w 23 = .A)) := fun z => h600 d u86 z u239
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  have u104 : (¬ (w 25 = .G)) := fun z => h1154 d u95 z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u4 : (¬ (w 0 = .G)) := fun z => h1462 d z u90 u95 u13 u83
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1413 d u4 u13 z u16 u15 u91)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 u99 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 u83 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u6 : (¬ (w 1 = .U)) := fun z => h152 d z u101 u127
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z u86 u123
  exact h2 d u5 u6 u7 u8

private theorem h1464 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (w 25 = .U) → (¬ (w 0 = .G)) → (w 24 = .C) → (w 21 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h852 d x3 x1 x0 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 x4 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 x6 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z x2 u127
  have u6 : (¬ (w 1 = .U)) := fun z => h136 d z x5 u123
  exact h2 d u5 u6 x0 x1

private theorem h1465 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .A) → (w 22 = .A) → False := by
  intro x0 x1
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x1 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h27 d x0 z)
  have u115 : (Compatible (w 0) (w 25)) := Classical.byContradiction (fun z => h103 d x0 u102 z)
  have u134 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h180 d u10 x1 z)
  exact h651 d u115 u134

private theorem h1466 {w : Sequence 26} (d : UniqueDesigns w target) : (Compatible (w 3) (w 24)) → (w 21 = .C) → False := by
  intro x0 x1
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u20 : (¬ (w 4 = .G)) := fun z => h1450 d z x1
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x1 z u240
  have u239 : (¬ (Compatible (w 21) (w 23))) := fun z => h681 d x0 z
  have u96 : (¬ (w 23 = .G)) := fun z => h601 d x1 z u239
  have u154 : (¬ (Compatible (w 4) (w 23))) := fun z => h1460 d z x0 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h1463 d z x0 x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u13 : (¬ (w 3 = .A)) := fun z => h1237 d u18 z
  have u93 : (¬ (w 23 = .A)) := fun z => h260 d u18 z u154
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d u82 u81 u13 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u94 : (¬ (w 23 = .U)) := fun z => h599 d u85 z u239
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h24 d u93 u94 z u96)
  have u104 : (¬ (w 25 = .G)) := fun z => h1154 d u95 z
  have u91 : (¬ (w 22 = .C)) := fun z => h61 d z u104
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 u91 u92)
  have u4 : (¬ (w 0 = .G)) := fun z => h1417 d z u14 u95 u82 u91 u81
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h1465 d z u89
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z u4)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h1464 d z u8 u102 u4 u99 u85 u83)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  exact h1082 d u7 u12

private theorem h1467 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 22 = .A) → False := by
  intro x0 x1
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x1 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u144 : (Compatible (w 3) (w 25)) := Classical.byContradiction (fun z => h219 d x0 u102 z)
  have u238 : (Compatible (w 21) (w 22)) := Classical.byContradiction (fun z => h596 d u86 x1 z)
  exact h685 d u144 u238

private theorem h1468 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .A) → (w 24 = .C) → (¬ (w 0 = .G)) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x3
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d x0 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h1465 d z x0
  have u13 : (¬ (w 3 = .A)) := fun z => h1467 d z x0
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d u82 u81 u13 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z x2)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h1464 d z u8 u102 x2 x1 u85 u83)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  exact h1082 d u7 u12

private theorem h1469 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 0 = .G)) → (w 21 = .C) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x2
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u16 : (¬ (w 3 = .G)) := fun z => h1087 d z u83
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z u82 u81
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x2 z u240
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d x0 z u100)
  have u89 : (¬ (w 22 = .A)) := fun z => h1468 d z u99 x1 x2
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x0 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u14 : (¬ (w 3 = .U)) := fun z => h1391 d u90 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d u82 u81 z u14)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d u13 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d u13 z
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1413 d x1 u13 z u16 u15 x0)
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u136 : (Compatible (w 2) (w 24)) := Classical.byContradiction (fun z => h190 d u12 u99 z)
  have u133 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h178 d u12 u83 z)
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h664 d z u136
  have u123 : (¬ (Compatible (w 1) (w 21))) := fun z => h657 d z u133
  have u6 : (¬ (w 1 = .U)) := fun z => h152 d z u101 u127
  have u5 : (¬ (w 1 = .A)) := fun z => h135 d z u86 u123
  exact h2 d u5 u6 u7 u8

private theorem h1470 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (w 22 = .C) → (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0 x1 x2
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u98 : (¬ (w 24 = .U)) := fun z => h215 d x0 z x2
  have u97 : (¬ (w 24 = .A)) := fun z => h604 d u86 z u240
  exact h1394 d x1 u97 u98

private theorem h1471 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 21 = .C) → False := by
  intro x0 x1
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u143 : (¬ (Compatible (w 3) (w 24))) := fun z => h1466 d z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h1470 d z x0 u143
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d u82 u81 u13 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h216 d u14 z u143
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  exact h1394 d x0 u97 u98

private theorem h1472 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .C) → False := by
  intro x0
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u84 : (¬ (w 20 = .G)) := fun z => h1139 d z x0
  have u100 : (¬ (w 24 = .G)) := fun z => h605 d x0 z u240
  have u82 : (¬ (w 20 = .U)) := fun z => h1451 d z x0
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d u81 u82 z u84)
  have u91 : (¬ (w 22 = .C)) := fun z => h1471 d z x0
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1469 d u91 z x0)
  have u96 : (¬ (w 23 = .G)) := fun z => h1151 d z u99
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u14 : (¬ (w 3 = .U)) := fun z => h1417 d u4 z u95 u82 u91 u81
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h918 d u82 u81 z u14)
  have u89 : (¬ (w 22 = .A)) := fun z => h1467 d u13 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1462 d u4 z u95 u13 u83
  exact h23 d u89 u90 u91 u92

private theorem h1473 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .G) → False := by
  intro x0
  have u87 : (¬ (w 21 = .C)) := fun z => h1472 d z
  exact h34 d x0 u87

private theorem h1475 {w : Sequence 26} (d : UniqueDesigns w target) : (w 20 = .C) → (¬ (w 22 = .C)) → (w 0 = .G) → (w 3 = .A) → False := by
  intro x0 x1 x2 x3
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u89 : (¬ (w 22 = .A)) := fun z => h1467 d x3 z
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x1 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h30 d x2 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1083 d z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x3
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z x0
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z x0
  have u95 : (¬ (w 23 = .C)) := fun z => h1462 d x2 u90 z x3 x0
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 x1 z u92)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d u96 z
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h585 d x0 u96 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1444 d x1 u99 z)
  have u232 : (¬ (Compatible (w 19) (w 25))) := fun z => h1282 d x2 z x0 x3 u100 u8 u96 u235
  exact h572 d u78 u101 u232

private theorem h1476 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (w 0 = .G) → (w 3 = .A) → (¬ (w 20 = .U)) → False := by
  intro x0 x1 x2 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u16 : (¬ (w 3 = .G)) := fun z => h1473 d z
  have u89 : (¬ (w 22 = .A)) := fun z => h1467 d x2 z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x2 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x3 u81
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z x0 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1475 d z x0 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 x3 u83 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1407 d x1 u101 z u86 u15 u83
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z x0 u96 u92)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d u95 z
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d u84 u95 z)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d x0 z u100)
  have u144 : (¬ (Compatible (w 3) (w 25))) := fun z => h683 d z u235
  exact h1403 d x1 u99 u235 u95 u90 u144 u16 u15

private theorem h1477 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → (w 3 = .A) → False := by
  intro x0 x1
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x1 z)
  have u97 : (¬ (w 24 = .A)) := fun z => h604 d u86 z u240
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x1
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d x0 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d x0 z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1426 d x0 u81 z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h1470 d x1 x0 z)
  have u98 : (w 24 = .U) := Classical.byContradiction (fun z => h1394 d x0 u97 z)
  have u95 : (¬ (w 23 = .C)) := fun z => h1154 d z u104
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u93 : (¬ (w 23 = .A)) := fun z => h1148 d z u98
  have u94 : (w 23 = .U) := Classical.byContradiction (fun z => h24 d u93 z u95 u96)
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u39 : (¬ (w 9 = .C)) := fun z => h1279 d z u17 u83
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h259 d u17 u94 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1456 d z u34 u86 u154 u143 u83
  have u33 : (¬ (w 8 = .A)) := fun z => h1171 d z u40 u39
  have u228 : (¬ (Compatible (w 18) (w 20))) := fun z => h1457 d z u40 u39 u17 u86 u154 u143
  have u76 : (¬ (w 18 = .G)) := fun z => h558 d z u83 u228
  have u35 : (¬ (w 8 = .C)) := fun z => h45 d z u76
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d u33 u34 u35 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z u36
  have u26 : (¬ (w 6 = .U)) := fun z => h1458 d z u24 u17 u83
  have u28 : (¬ (w 6 = .G)) := fun z => h1459 d z u24 u22 u86 u154 u143 u83
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u171 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h327 d u25 u86 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h1287 d u25 u22 z u78 u83)
  have u177 : (¬ (Compatible (w 7) (w 20))) := fun z => h675 d u143 u154 u171 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h41 d u23 z)
  exact h354 d u32 u83 u177

private theorem h1478 {w : Sequence 26} (d : UniqueDesigns w target) : (w 1 = .U) → (w 3 = .A) → (¬ (w 20 = .U)) → False := by
  intro x0 x1 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1473 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h1477 d z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x2 u81
  have u4 : (¬ (w 0 = .G)) := fun z => h1476 d u91 z x1 x2
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1413 d u4 x1 z u16 u15 u91)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h1467 d x1 z
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u117 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h112 d x0 x1 z)
  have u127 : (Compatible (w 1) (w 25)) := Classical.byContradiction (fun z => h152 d x0 u101 z)
  have u135 : (¬ (Compatible (w 2) (w 23))) := fun z => h663 d u127 z
  have u136 : (¬ (Compatible (w 2) (w 24))) := fun z => h664 d u127 z
  have u95 : (¬ (w 23 = .C)) := fun z => h186 d u12 z u135
  have u99 : (¬ (w 24 = .C)) := fun z => h190 d u12 z u136
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 u91 z u92)
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1444 d u91 u99 z)
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h1409 d u117 z u3 u96 x2 u81
  exact h101 d u3 u100 u114

private theorem h1479 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → (¬ (w 20 = .U)) → False := by
  intro x0 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h1473 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x1 u81
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h31 d x0 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h802 d x0 z
  have u18 : (¬ (w 4 = .U)) := fun z => h1237 d z x0
  have u89 : (¬ (w 22 = .A)) := fun z => h1467 d x0 z
  have u91 : (¬ (w 22 = .C)) := fun z => h1477 d z x0
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d u89 z u91 u92)
  have u4 : (¬ (w 0 = .G)) := fun z => h1476 d u91 z x0 x1
  have u101 : (w 25 = .A) := Classical.byContradiction (fun z => h60 d u90 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h916 d u90 z
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1413 d u4 x0 z u16 u15 u91)
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u6 : (¬ (w 1 = .U)) := fun z => h1478 d z x0 x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d z u6 u7 u8)
  have u123 : (Compatible (w 1) (w 21)) := Classical.byContradiction (fun z => h135 d u5 u86 z)
  have u124 : (Compatible (w 1) (w 22)) := Classical.byContradiction (fun z => h139 d u5 u90 z)
  have u133 : (¬ (Compatible (w 2) (w 20))) := fun z => h657 d u123 z
  have u113 : (¬ (Compatible (w 0) (w 23))) := fun z => h640 d z u124
  have u114 : (¬ (Compatible (w 0) (w 24))) := fun z => h644 d z u124
  have u83 : (¬ (w 20 = .C)) := fun z => h178 d u12 z u133
  have u96 : (¬ (w 23 = .G)) := fun z => h97 d u3 z u113
  have u100 : (¬ (w 24 = .G)) := fun z => h101 d u3 z u114
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 x1 u83 z)
  have u95 : (w 23 = .C) := Classical.byContradiction (fun z => h1313 d z u91 u96 u92)
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d u91 z u100)
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d u84 u95 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d z u18 u19 u20)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h35 d u17 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1236 d u17 z
  have u22 : (¬ (w 5 = .U)) := fun z => h1244 d z u17
  have u28 : (¬ (w 6 = .G)) := fun z => h1361 d z u17 u84
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h572 d u78 u101 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1356 d z u232 u84 x0 u235
  have u33 : (¬ (w 8 = .A)) := fun z => h1359 d z u39 u17 u84
  have u40 : (¬ (w 9 = .G)) := fun z => h1281 d z u33 u34
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h1341 d u40 u39 z u232 u34 u78 u84 u5 u3 u235)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h46 d u36 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1016 d z u36
  have u187 : (Compatible (w 8) (w 23)) := Classical.byContradiction (fun z => h394 d u36 u95 z)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h557 d u75 u84 z)
  have u148 : (¬ (Compatible (w 4) (w 9))) := fun z => h699 d z u228
  have u38 : (¬ (w 9 = .U)) := fun z => h235 d u17 z u148
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d z u38 u39 u40)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h439 d u37 u86 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1360 d z u199 u228 u187 u84 x0 u99
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d z u26 u27 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h1096 d u25 z
  have u169 : (Compatible (w 6) (w 19)) := Classical.byContradiction (fun z => h319 d u25 u78 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h39 d z u30
  have u160 : (¬ (Compatible (w 5) (w 20))) := fun z => h713 d z u169
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  exact h285 d u23 u84 u160

private theorem h1480 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → (¬ (w 22 = .C)) → (¬ (w 20 = .U)) → False := by
  intro x0 x1 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u13 : (¬ (w 3 = .A)) := fun z => h1479 d z x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d x2 u81 u13 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x1 u92)
  have u1 : (¬ (w 0 = .A)) := fun z => h1465 d z u89
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u100 : (¬ (w 24 = .G)) := fun z => h1150 d x0 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1417 d z u14 x0 x2 x1 u81
  have u99 : (w 24 = .C) := Classical.byContradiction (fun z => h1444 d x1 z u100)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d u1 u2 z u4)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u135 : (Compatible (w 2) (w 23)) := Classical.byContradiction (fun z => h186 d u12 x0 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h1464 d u7 u8 u102 u4 u99 u85 z
  have u127 : (¬ (Compatible (w 1) (w 25))) := fun z => h663 d z u135
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d u81 x2 u83 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h151 d z u102 u127
  have u19 : (¬ (w 4 = .C)) := fun z => h1090 d z u84
  have u79 : (¬ (w 19 = .C)) := fun z => h1134 d z u84
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h586 d u84 x0 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d u5 z u7 u8)
  have u20 : (¬ (w 4 = .G)) := fun z => h38 d z u79
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h36 d u18 z)
  have u232 : (Compatible (w 19) (w 25)) := Classical.byContradiction (fun z => h571 d u77 u102 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h1331 d z u232 u84 u14 u99 x0 u235
  exact h1329 d u23 u6 u3 u232 u84 u14 u235

private theorem h1481 {w : Sequence 26} (d : UniqueDesigns w target) : (w 0 = .C) → (¬ (w 22 = .C)) → (¬ (w 20 = .U)) → False := by
  intro x0 x1 x2
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u95 : (¬ (w 23 = .C)) := fun z => h1480 d z x1 x2
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 x1 z u92)
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d u96 z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1444 d x1 u99 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1479 d z x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d x2 u81 u13 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x1 u92)
  have u1 : (¬ (w 0 = .A)) := fun z => h1465 d z u89
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h29 d x0 z)
  have u113 : (Compatible (w 0) (w 23)) := Classical.byContradiction (fun z => h97 d x0 u96 z)
  have u114 : (Compatible (w 0) (w 24)) := Classical.byContradiction (fun z => h101 d x0 u100 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1082 d z u12
  have u124 : (¬ (Compatible (w 1) (w 22))) := fun z => h640 d u113 z
  have u117 : (¬ (Compatible (w 1) (w 3))) := fun z => h1409 d z u114 x0 u96 x2 u81
  exact h1411 d u14 u117 u124 u7 u8 x1

private theorem h1482 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 22 = .C)) → (¬ (w 20 = .U)) → False := by
  intro x0 x1
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  have u13 : (¬ (w 3 = .A)) := fun z => h1479 d z x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d x1 u81 u13 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h1391 d z u14
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u2 : (¬ (w 0 = .U)) := fun z => h913 d u14 z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h917 d z x1 u81
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d z u90 x0 u92)
  have u102 : (w 25 = .U) := Classical.byContradiction (fun z => h59 d u89 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h1465 d z u89
  have u8 : (¬ (w 1 = .G)) := fun z => h1461 d z u2 u1
  have u95 : (¬ (w 23 = .C)) := fun z => h1480 d z x0 x1
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1313 d u95 x0 z u92)
  have u99 : (¬ (w 24 = .C)) := fun z => h1151 d u96 z
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1444 d x0 u99 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h1481 d z x0 x1
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d u1 u2 u3 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1063 d u4 u8 u100 u102 u85 u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u235 : (Compatible (w 20) (w 23)) := Classical.byContradiction (fun z => h585 d u83 u96 z)
  have u232 : (¬ (Compatible (w 19) (w 25))) := fun z => h1310 d u83 z u4 u14 u100 u8 u96 u235
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u77 : (¬ (w 19 = .A)) := fun z => h571 d z u102 u232
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  exact h36 d u18 u77

private theorem h1483 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .A)) → (¬ (w 20 = .U)) → False := by
  intro x0 x1
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h918 d x1 u81 x0 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h32 d u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1315 d z u14
  have u98 : (¬ (w 24 = .U)) := fun z => h603 d u85 z u240
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1482 d z x1)
  have u104 : (w 25 = .G) := Classical.byContradiction (fun z => h61 d u91 z)
  have u96 : (¬ (w 23 = .G)) := fun z => h1142 d u91 z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1426 d u91 u81 z)
  have u97 : (w 24 = .A) := Classical.byContradiction (fun z => h1394 d u91 z u98)
  have u95 : (¬ (w 23 = .C)) := fun z => h1154 d z u104
  have u20 : (¬ (w 4 = .G)) := fun z => h1091 d z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h1135 d z u83
  have u94 : (¬ (w 23 = .U)) := fun z => h1149 d z u97
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h216 d u14 u97 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h37 d z u80
  have u93 : (w 23 = .A) := Classical.byContradiction (fun z => h24 d z u94 u95 u96)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d u17 z u19 u20)
  have u39 : (¬ (w 9 = .C)) := fun z => h1295 d z u18 u83
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h260 d u18 u93 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1454 d z u18 u85 u154 u143 u83)
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h388 d u34 u85 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1014 d u34 z u39)
  have u198 : (¬ (Compatible (w 9) (w 20))) := fun z => h676 d u143 u154 u186 z
  exact h438 d u40 u83 u198

private theorem h1484 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 20 = .U)) → False := by
  intro x0
  have u13 : (¬ (w 3 = .A)) := fun z => h1479 d z x0
  exact h1483 d u13 x0

private theorem h1485 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .A) → False := by
  intro x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  exact h1084 d x0 u82

private theorem h1486 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .A) → False := by
  intro x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  exact h1088 d x0 u82

private theorem h1487 {w : Sequence 26} (d : UniqueDesigns w target) : (w 19 = .A) → False := by
  intro x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  exact h1132 d x0 u82

private theorem h1488 {w : Sequence 26} (d : UniqueDesigns w target) : (w 21 = .A) → False := by
  intro x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  exact h1137 d u82 x0

private theorem h1489 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .U) → False := by
  intro x0
  have u77 : (¬ (w 19 = .A)) := fun z => h1487 d z
  exact h36 d x0 u77

private theorem h1490 {w : Sequence 26} (d : UniqueDesigns w target) : (w 3 = .U) → False := by
  intro x0
  have u85 : (¬ (w 21 = .A)) := fun z => h1488 d z
  exact h32 d x0 u85

private theorem h1491 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 3 = .C)) → False := by
  intro x0
  have u14 : (¬ (w 3 = .U)) := fun z => h1490 d z
  have u13 : (¬ (w 3 = .A)) := fun z => h1485 d z
  have u16 : (¬ (w 3 = .G)) := fun z => h1473 d z
  exact h4 d u13 u14 x0 u16

private theorem h1492 {w : Sequence 26} (d : UniqueDesigns w target) : (w 22 = .C) → False := by
  intro x0
  have u14 : (¬ (w 3 = .U)) := fun z => h1490 d z
  have u13 : (¬ (w 3 = .A)) := fun z => h1485 d z
  have u81 : (¬ (w 20 = .A)) := fun z => h1447 d z
  exact h1424 d u14 u13 x0 u81

private theorem h1493 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 21 = .G)) → False := by
  intro x0
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1491 d z)
  exact h33 d u15 x0

private theorem h1496 {w : Sequence 26} (d : UniqueDesigns w target) : (w 4 = .G) → False := by
  intro x0
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1491 d z)
  exact h1169 d x0 u15

private theorem h1500 {w : Sequence 26} (d : UniqueDesigns w target) : (w 24 = .C) → False := by
  intro x0
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h1493 d z)
  have u240 : (¬ (Compatible (w 21) (w 24))) := fun z => h1368 d z
  exact h606 d u88 x0 u240

private theorem h1501 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 4 = .C)) → False := by
  intro x0
  have u20 : (¬ (w 4 = .G)) := fun z => h1496 d z
  have u17 : (¬ (w 4 = .A)) := fun z => h1486 d z
  have u18 : (¬ (w 4 = .U)) := fun z => h1489 d z
  exact h5 d u17 u18 x0 u20

private theorem h1502 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 24 = .G)) → False := by
  intro x0
  have u99 : (¬ (w 24 = .C)) := fun z => h1500 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h1492 d z
  exact h1444 d u91 u99 x0

private theorem h1503 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 19 = .G)) → False := by
  intro x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  exact h37 d u19 x0

private theorem h1504 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .G) → False := by
  intro x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  exact h1178 d x0 u19

private theorem h1505 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .G) → False := by
  intro x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  exact h1179 d x0 u19

private theorem h1506 {w : Sequence 26} (d : UniqueDesigns w target) : (w 23 = .C) → False := by
  intro x0
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1502 d z)
  exact h1150 d x0 u100

private theorem h1508 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 3) (w 24))) → False := by
  intro x0
  have u100 : (w 24 = .G) := Classical.byContradiction (fun z => h1502 d z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1491 d z)
  exact h217 d u15 u100 x0

private theorem h1509 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 23 = .G)) → False := by
  intro x0
  have u95 : (¬ (w 23 = .C)) := fun z => h1506 d z
  have u91 : (¬ (w 22 = .C)) := fun z => h1492 d z
  have u92 : (¬ (w 22 = .G)) := fun z => h1385 d z
  exact h1313 d u95 u91 x0 u92

private theorem h1515 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 4) (w 23))) → False := by
  intro x0
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h1509 d z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  exact h261 d u19 u96 x0

private theorem h1523 {w : Sequence 26} (d : UniqueDesigns w target) : (w 8 = .U) → False := by
  intro x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h1493 d z)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h1515 d z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h1508 d z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h44 d x0 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1211 d x0 z u19 u82)
  have u228 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h555 d u73 u82 z)
  have u199 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h441 d u39 u88 z)
  exact h677 d u143 u154 u199 u228

private theorem h1524 {w : Sequence 26} (d : UniqueDesigns w target) : (w 5 = .U) → False := by
  intro x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1501 d z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h40 d x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1093 d x0 z
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d z u29
  have u177 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h351 d u29 u82 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u146 : (¬ (Compatible (w 4) (w 6))) := fun z => h693 d z u177
  exact h229 d u19 u28 u146

private theorem h1525 {w : Sequence 26} (d : UniqueDesigns w target) : (w 9 = .G) → False := by
  intro x0
  have u34 : (¬ (w 8 = .U)) := fun z => h1523 d z
  have u24 : (¬ (w 5 = .G)) := fun z => h1504 d z
  have u22 : (¬ (w 5 = .U)) := fun z => h1524 d z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h1493 d z)
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h1515 d z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h1508 d z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1281 d x0 z u34)
  have u21 : (¬ (w 5 = .A)) := fun z => h1026 d z u33
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d u21 u22 z u24)
  have u28 : (¬ (w 6 = .G)) := fun z => h1094 d u23 z
  have u161 : (Compatible (w 5) (w 21)) := Classical.byContradiction (fun z => h289 d u23 u88 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h269 d u23 x0 z)
  have u170 : (¬ (Compatible (w 6) (w 20))) := fun z => h674 d u143 u154 u161 z
  have u163 : (¬ (Compatible (w 6) (w 8))) := fun z => h704 d u156 z
  have u25 : (¬ (w 6 = .A)) := fun z => h323 d z u82 u170
  have u26 : (¬ (w 6 = .U)) := fun z => h296 d z u33 u163
  exact h7 d u25 u26 u27 u28

private theorem h1526 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 9 = .C)) → False := by
  intro x0
  have u34 : (¬ (w 8 = .U)) := fun z => h1523 d z
  have u36 : (¬ (w 8 = .G)) := fun z => h1505 d z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h1493 d z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1524 d z
  have u24 : (¬ (w 5 = .G)) := fun z => h1504 d z
  have u154 : (Compatible (w 4) (w 23)) := Classical.byContradiction (fun z => h1515 d z)
  have u143 : (Compatible (w 3) (w 24)) := Classical.byContradiction (fun z => h1508 d z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1525 d z
  have u27 : (¬ (w 6 = .C)) := fun z => h1436 d z
  have u33 : (¬ (w 8 = .A)) := fun z => h1171 d z u40 x0
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d u33 u34 z u36)
  have u23 : (¬ (w 5 = .C)) := fun z => h1177 d z u35
  have u186 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h389 d u35 u88 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d z u22 u23 u24)
  have u198 : (¬ (Compatible (w 9) (w 20))) := fun z => h676 d u143 u154 u186 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h39 d u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h1092 d u21 z
  have u37 : (¬ (w 9 = .A)) := fun z => h435 d z u82 u198
  have u25 : (¬ (w 6 = .A)) := fun z => h1096 d z u30
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d u37 z x0 u40)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d u25 u26 u27 z)
  have u156 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h267 d u21 u38 z)
  have u163 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h298 d u28 u35 z)
  exact h704 d u156 u163

private theorem h1531 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (w 8 = .A)) → False := by
  intro x0
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1526 d z)
  have u34 : (¬ (w 8 = .U)) := fun z => h1523 d z
  exact h1248 d u39 x0 u34

private theorem h1532 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 9) (w 19))) → False := by
  intro x0
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h1526 d z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h1503 d z)
  exact h433 d u39 u80 x0

private theorem h1540 {w : Sequence 26} (d : UniqueDesigns w target) : (¬ (Compatible (w 8) (w 20))) → False := by
  intro x0
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h1531 d z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h1484 d z)
  exact h383 d u33 u82 x0

private theorem h1542 {w : Sequence 26} (d : UniqueDesigns w target) : False := by
  have u185 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h1540 d z)
  have u197 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h1532 d z)
  exact h722 d u185 u197

theorem obstruction : MotifFree target ∧ IsMaximalHelixRun target (edge! 0 2) 1 ∧ ¬ Designable target :=
  ⟨by decide +kernel, by decide +kernel, fun ⟨_,d⟩ => h1542 d⟩
#print axioms obstruction
end TripleWitness
