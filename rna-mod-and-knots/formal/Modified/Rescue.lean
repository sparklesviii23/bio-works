/-
Theorem M3 (formal part): modified nucleotides rescue an impossible Eterna100 target.

Eterna100 V1 puzzle #67 (`T67`, 61 nt) has no design with A, C, G, U in Full Turner 2004 (-d2): it contains a motif
whose rival structure is at least as good for every word (certificate 591 of the Eterna100 study, ../eterna-open; the
exact maximum of E(rival) - E(motif) over all ACGU words is -0.20 kcal/mol, tools/motif_mod).  With modified letters the
same rival is no longer always as good, and the target becomes designable:

* `p67_m1Psi`: a word over A, C, G, m1Ψ (global U ↦ m1Ψ: no U at all) has `T67` as its unique optimum, gap 0.05 kcal/mol;
* `p67_m6A`: a word over A, C, G, U, m6A, gap 0.05 kcal/mol;
* `p67_inosine`: a word over A, C, G, U, I, gap 1.76 kcal/mol, `P ≥ 94.13 %`;
* `p67_all`: a word over all eight letters, gap 1.98 kcal/mol, `P ≥ 95.37 %`.

The gaps of the first three words are the largest possible: the exact maxima of E(rival) - E(motif) over the
alphabets A, C, G, m1Ψ; A, C, G, U, m6A; and A, C, G, U, I are 0.05, 0.05 and 1.76 kcal/mol (data/m3_motifs.tsv), and the
rival embedded in `T67` is a structure of every word with energy at most E(T67) plus that maximum.
Author: Pomirleanu Vlad-Andrei
-/
import Modified.CertsM3
namespace Modified
open Turner (Base SS)
set_option maxRecDepth 100000

/-- Eterna100 V1 puzzle #67. -/
def T67 : SS := ss! "......(.........((((.....)))).........)......................"

/-- The best other structure of all four designs: the inner hairpin alone. -/
def R67 : SS := ss! "................((((.....))))................................"

def p67M : List MBase := mrna! "ACCCCCCGAAAAACAAGMCCAAAAAGGAMGAAAAAAAAGMAACAAAAMCAAACCAAAAAAA"
def p67S : List MBase := mrna! "SAAAACGGAAASAAASGGUCGSAAAGACUGAAAAAAAACSAAASAAAASASCACSAAAAAA"
def p67I : List MBase := mrna! "AAAAAGIGAAAAAAAAICCCGAAAAIGIUGAAAAAGAAUAGAAGAGAGAGAGAGAGAAGGA"
def p67All : List MBase := mrna! "ACCAACIACCASAACSIICCSCSMCGICPGCCCCAACAMACCACACCCCCCCCCCCCCCAC"

/-- Global U ↦ m1Ψ: `E = −4.16` kcal/mol, gap 0.05 kcal/mol, `P ≥ 41.65 %`. -/
theorem p67_m1Psi : CertifiedMod p67M T67 R67 (-416) 5 4165 10000 :=
  certifiedMod Certs.p67_M_dp Certs.p67_M_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- m6A: `E = −4.07` kcal/mol, gap 0.05 kcal/mol, `P ≥ 49.06 %`. -/
theorem p67_m6A : CertifiedMod p67S T67 R67 (-407) 5 4906 10000 :=
  certifiedMod Certs.p67_S_dp Certs.p67_S_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Inosine: `E = −7.62` kcal/mol, gap 1.76 kcal/mol, `P ≥ 94.13 %`. -/
theorem p67_inosine : CertifiedMod p67I T67 R67 (-762) 176 9413 10000 :=
  certifiedMod Certs.p67_I_dp Certs.p67_I_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- All eight letters: `E = −8.80` kcal/mol, gap 1.98 kcal/mol, `P ≥ 95.37 %`. -/
theorem p67_all_energy : menergy p67All T67 = -880 := by decide +kernel

set_option maxHeartbeats 4000000 in
theorem p67_all_unique : MUniqueMFE p67All T67 198 := munique_of_check (c := Certs.p67_all_dp) (by decide +kernel)

theorem p67_all_attained : MCompat p67All R67 ∧ R67 ≠ T67 ∧ menergy p67All R67 = -880 + 198 := by decide +kernel

set_option maxHeartbeats 4000000 in
theorem p67_all_prob : ((9537 : Nat) : ℝ) / (10000 : Nat) ≤ MP T67 p67All := mprob_of_check (d := Certs.p67_all_mc) (by decide +kernel)

theorem p67_all : CertifiedMod p67All T67 R67 (-880) 198 9537 10000 :=
  ⟨p67_all_energy, p67_all_unique, p67_all_attained, p67_all_prob⟩

/-- **Theorem M3 (rescue of Eterna100 V1 #67).**  The target is designable over each of the alphabets
{A, C, G, m1Ψ}, {A, C, G, U, m6A}, {A, C, G, U, I} and over all eight letters. -/
theorem m3_rescue_p67 :
    MDesignable [.A, .C, .G, .M] T67 ∧ MDesignable [.A, .C, .G, .U, .S] T67 ∧
    MDesignable [.A, .C, .G, .U, .I] T67 ∧ MDesignable [.A, .C, .G, .U, .P, .M, .S, .I] T67 :=
  ⟨⟨_, _, by decide, p67_m1Psi.unique⟩, ⟨_, _, by decide, p67_m6A.unique⟩,
   ⟨_, _, by decide, p67_inosine.unique⟩, ⟨_, _, by decide, p67_all.unique⟩⟩

end Modified
