/-
FRONTIER 5.  Design with a fixed translation and forbidden patterns (Full Turner 2004, dangles -d2, 37 °C).

The peptide LEVLFQGP is the recognition site of the HRV 3C protease; it has 18432 synonymous words with 24 letters.  YPYDVPDYA is the HA tag.

* `protease_design`, `tag_design`: synonymous words that encode the two peptides and have a given fold as unique optimum with probability at least 97 and 96 percent, GC content
  between 40 and 60 percent, no run of four equal letters and no G-quadruplex pattern.
* `code_impossibility`: the hairpin `.......((((.....))))....` has an unrestricted design with probability 99.7 percent.  6144 of the 18432 synonymous words of LEVLFQGP can form it.
  **None of them** has it as its unique optimum: the genetic code excludes this fold for this peptide.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.Codons
import Frontiers.CertsCodon
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000
set_option Elab.async false

/-- All demands on a synonymous design. -/
structure SynonymousDesign (p : List Amino) (T : SS) (w : List Base) (gap : Int) (prob : ℝ) : Prop where
  /-- `w` encodes the peptide -/
  synonymous : Syn p w
  /-- `T` is the unique optimum with this gap -/
  unique : UniqueMFE w T gap
  /-- equilibrium probability at 37 °C -/
  probability : prob ≤ P T w
  /-- GC content between 40 and 60 percent -/
  balanced : Balanced w
  /-- no four equal letters in a row -/
  runs : maxRun w ≤ 3 ∧ ¬ HasRun 4 w
  /-- no `G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊` -/
  quadruplex : ¬ HasGQuadruplex w

theorem synonymousDesign {p : List Amino} {T : SS} {w : List Base} {gap : Int} {a b : Nat} (c : Cert) (d : NCert)
    (h0 : (decide (translate w = some p) && decide (Balanced w) && decide (maxRun w ≤ 3) && decide (w.count .G < 12)) = true)
    (h1 : uniqueCheck (full w) w.length T gap c = true) (h2 : probCheck (full w) w.length T a b d = true) : SynonymousDesign p T w gap ((a : ℝ) / b) := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact ⟨h0.1.1.1, unique_of_check h1, (prob_ge_of_check h2).2.1, h0.1.1.2, ⟨h0.1.2, fun h => by have := run_le h; have := h0.1.2; omega⟩, noGQuadruplex_of_count h0.2⟩

/-! ## Two certified designs -/

/-- The recognition site of the HRV 3C protease, LEVLFQGP. -/
def proteaseSite : List Amino := [.Leu, .Glu, .Val, .Leu, .Phe, .Gln, .Gly, .Pro]
/-- The HA tag, YPYDVPDYA. -/
def haTag : List Amino := [.Tyr, .Pro, .Tyr, .Asp, .Val, .Pro, .Asp, .Tyr, .Ala]

/-- The peptide has 18432 synonymous words. -/
theorem protease_space : (synList proteaseSite).length = 18432 := by decide +kernel

/-- **Synonymous design for LEVLFQGP**: a hairpin with seven pairs, gap 2.9 kcal/mol, `P ≥ 97.41 %`. -/
theorem protease_design : SynonymousDesign proteaseSite (ss! "(((((((....)))))))......") (rna! "CUGGAAGUACUCUUCCAGGGCCCU") 290 ((9741 : Nat) / (10000 : Nat)) :=
  synonymousDesign Certs.protease_z Certs.protease_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **Synonymous design for the HA tag**: a hairpin with seven pairs and a loop of seven sites, `P ≥ 96.85 %`. -/
theorem tag_design : SynonymousDesign haTag (ss! ".....(((((((.......))))))).") (rna! "UACCCGUAUGAUGUACCUGAUUAUGCA") 290 ((9685 : Nat) / (10000 : Nat)) :=
  synonymousDesign Certs.tag_z Certs.tag_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## A fold that the genetic code excludes -/

/-- A hairpin with four pairs. -/
def blockedFold : SS := ss! ".......((((.....))))...."

/-- Without the demand on the translation the hairpin is easy to design: gap 3.8 kcal/mol and `P ≥ 99.74 %`. -/
theorem free_design : UniqueMFE (rna! "AAAAAAAGGCCGAAAAGGCCAAAA") blockedFold 380 ∧ (9974 : ℝ) / 10000 ≤ P blockedFold (rna! "AAAAAAAGGCCGAAAAGGCCAAAA") := by
  refine ⟨unique_of_check (c := Certs.free_z) (by decide +kernel), ?_⟩
  have h := (prob_ge_of_check (L := full (rna! "AAAAAAAGGCCGAAAAGGCCAAAA")) (n := 24) (T := blockedFold) (p := 9974) (q := 10000) (c := Certs.free_mc) (by decide +kernel)).2.1
  exact_mod_cast h

/-- Four structures that are enough to beat or tie the hairpin on all synonymous words. -/
def rivals : List SS := [ss! "........................", ss! "........(((......)))....", ss! "...(..(((((.....))))))..", ss! "......(.(((......))).).."]

/-- The peptide without its first three amino acids. -/
def tail : List Amino := [.Leu, .Phe, .Gln, .Gly, .Pro]

private theorem blocked000 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked001 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked002 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked003 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked010 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked011 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked012 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked013 : blockedAfter blockedFold rivals tail [.C, .U, .A, .G, .A, .G, .G, .U, .U] = true := by decide +kernel
private theorem blocked100 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked101 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked102 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked103 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked110 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked111 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked112 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked113 : blockedAfter blockedFold rivals tail [.C, .U, .C, .G, .A, .G, .G, .U, .U] = true := by decide +kernel
private theorem blocked200 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked201 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked202 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked203 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked210 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked211 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked212 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked213 : blockedAfter blockedFold rivals tail [.C, .U, .G, .G, .A, .G, .G, .U, .U] = true := by decide +kernel
private theorem blocked300 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked301 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked302 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked303 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked310 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked311 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked312 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked313 : blockedAfter blockedFold rivals tail [.C, .U, .U, .G, .A, .G, .G, .U, .U] = true := by decide +kernel
private theorem blocked400 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked401 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked402 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked403 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked410 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked411 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked412 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked413 : blockedAfter blockedFold rivals tail [.U, .U, .A, .G, .A, .G, .G, .U, .U] = true := by decide +kernel
private theorem blocked500 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .A, .G, .U, .A] = true := by decide +kernel
private theorem blocked501 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .A, .G, .U, .C] = true := by decide +kernel
private theorem blocked502 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .A, .G, .U, .G] = true := by decide +kernel
private theorem blocked503 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .A, .G, .U, .U] = true := by decide +kernel
private theorem blocked510 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .G, .G, .U, .A] = true := by decide +kernel
private theorem blocked511 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .G, .G, .U, .C] = true := by decide +kernel
private theorem blocked512 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .G, .G, .U, .G] = true := by decide +kernel
private theorem blocked513 : blockedAfter blockedFold rivals tail [.U, .U, .G, .G, .A, .G, .G, .U, .U] = true := by decide +kernel

private theorem codons_Leu : codonsOf .Leu = [[.C, .U, .A], [.C, .U, .C], [.C, .U, .G], [.C, .U, .U], [.U, .U, .A], [.U, .U, .G]] := by decide
private theorem codons_Glu : codonsOf .Glu = [[.G, .A, .A], [.G, .A, .G]] := by decide
private theorem codons_Val : codonsOf .Val = [[.G, .U, .A], [.G, .U, .C], [.G, .U, .G], [.G, .U, .U]] := by decide

private theorem all_blocked : ∀ u ∈ codonsOf .Leu, ∀ v ∈ codonsOf .Glu, ∀ t ∈ codonsOf .Val, blockedAfter blockedFold rivals tail (u ++ (v ++ t)) = true := by
  rw [codons_Leu, codons_Glu, codons_Val]
  intro u hu v hv t ht
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hu hv ht
  rcases hu with rfl | rfl | rfl | rfl | rfl | rfl <;> rcases hv with rfl | rfl <;> rcases ht with rfl | rfl | rfl | rfl
  · exact blocked000
  · exact blocked001
  · exact blocked002
  · exact blocked003
  · exact blocked010
  · exact blocked011
  · exact blocked012
  · exact blocked013
  · exact blocked100
  · exact blocked101
  · exact blocked102
  · exact blocked103
  · exact blocked110
  · exact blocked111
  · exact blocked112
  · exact blocked113
  · exact blocked200
  · exact blocked201
  · exact blocked202
  · exact blocked203
  · exact blocked210
  · exact blocked211
  · exact blocked212
  · exact blocked213
  · exact blocked300
  · exact blocked301
  · exact blocked302
  · exact blocked303
  · exact blocked310
  · exact blocked311
  · exact blocked312
  · exact blocked313
  · exact blocked400
  · exact blocked401
  · exact blocked402
  · exact blocked403
  · exact blocked410
  · exact blocked411
  · exact blocked412
  · exact blocked413
  · exact blocked500
  · exact blocked501
  · exact blocked502
  · exact blocked503
  · exact blocked510
  · exact blocked511
  · exact blocked512
  · exact blocked513

/-- **Certified impossibility for a synonymous space.**  No word that encodes LEVLFQGP has the hairpin as its unique optimum, with any gap. -/
theorem no_protease_hairpin {w : List Base} (hw : Syn proteaseSite w) (gap : Int) : ¬ UniqueMFE w blockedFold gap :=
  no_synonymous_design (x := .Leu) (y := .Glu) (z := .Val) (p := tail) all_blocked hw gap

/-- Number of compatible words with the first two codons `u` and `v`. -/
def compatCount (u v : List Base) : Nat := (synList (.Val :: tail)).countP fun r => decide (Compat (u ++ (v ++ r)) blockedFold)

private theorem count00 : compatCount [.C, .U, .A] [.G, .A, .A] = 512 := by decide +kernel
private theorem count01 : compatCount [.C, .U, .A] [.G, .A, .G] = 512 := by decide +kernel
private theorem count10 : compatCount [.C, .U, .C] [.G, .A, .A] = 512 := by decide +kernel
private theorem count11 : compatCount [.C, .U, .C] [.G, .A, .G] = 512 := by decide +kernel
private theorem count20 : compatCount [.C, .U, .G] [.G, .A, .A] = 512 := by decide +kernel
private theorem count21 : compatCount [.C, .U, .G] [.G, .A, .G] = 512 := by decide +kernel
private theorem count30 : compatCount [.C, .U, .U] [.G, .A, .A] = 512 := by decide +kernel
private theorem count31 : compatCount [.C, .U, .U] [.G, .A, .G] = 512 := by decide +kernel
private theorem count40 : compatCount [.U, .U, .A] [.G, .A, .A] = 512 := by decide +kernel
private theorem count41 : compatCount [.U, .U, .A] [.G, .A, .G] = 512 := by decide +kernel
private theorem count50 : compatCount [.U, .U, .G] [.G, .A, .A] = 512 := by decide +kernel
private theorem count51 : compatCount [.U, .U, .G] [.G, .A, .G] = 512 := by decide +kernel

private theorem all_counts : ∀ u ∈ codonsOf .Leu, ∀ v ∈ codonsOf .Glu, compatCount u v = 512 := by
  rw [codons_Leu, codons_Glu]
  intro u hu v hv
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hu hv
  rcases hu with rfl | rfl | rfl | rfl | rfl | rfl <;> rcases hv with rfl | rfl
  · exact count00
  · exact count01
  · exact count10
  · exact count11
  · exact count20
  · exact count21
  · exact count30
  · exact count31
  · exact count40
  · exact count41
  · exact count50
  · exact count51

/-- 6144 of the synonymous words are compatible with the hairpin; the impossibility is not a matter of the pairing rules. -/
theorem compatible_words : (synList proteaseSite).countP (fun w => decide (Compat w blockedFold)) = 6144 := by
  have h := countP_const (q := fun w => decide (Compat w blockedFold)) (x := .Leu) (y := .Glu) (p := .Val :: tail) (c := 512) all_counts
  rw [codons_Leu, codons_Glu] at h
  exact h

/-- **The genetic code against the fold.**  The hairpin is designable with probability above 99.7 percent, thousands of synonymous words of the peptide can form it, and no
synonymous word designs it. -/
theorem code_impossibility :
    (∃ w, UniqueMFE w blockedFold 380 ∧ (9974 : ℝ) / 10000 ≤ P blockedFold w) ∧ (∃ w, Syn proteaseSite w ∧ Compat w blockedFold) ∧
    ∀ w, Syn proteaseSite w → ∀ gap, ¬ UniqueMFE w blockedFold gap := by
  refine ⟨⟨_, free_design⟩, ?_, fun _ hw gap => no_protease_hairpin hw gap⟩
  have h : 0 < (synList proteaseSite).countP (fun w => decide (Compat w blockedFold)) := by rw [compatible_words]; decide
  obtain ⟨w, hw, hc⟩ := List.countP_pos_iff.1 h
  exact ⟨w, (mem_synList _ w).1 hw, of_decide_eq_true hc⟩

end Frontiers
