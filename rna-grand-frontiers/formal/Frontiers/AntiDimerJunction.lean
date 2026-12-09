/-
An anti-dimer design for a three-way junction.  The checks for two strands of 43 sites are split into parts.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.Concentration
import Frontiers.CertsDimer
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000
set_option Elab.async false

def mono_junction43d : List Base := rna! "AGGGCCAGGCGCUCCGGCGCCAGGGGCUCCGGCCCCAGGCCCA"
def fold_junction43d : SS := ss! ".(((((.(((((....))))).(((((....))))).)))))."
private theorem junction43d_v0 : validPairs (full mono_junction43d) 43 Certs.junction43d_z 0 2 = true := by decide +kernel
private theorem junction43d_v1 : validPairs (full mono_junction43d) 43 Certs.junction43d_z 2 3 = true := by decide +kernel
private theorem junction43d_v2 : validPairs (full mono_junction43d) 43 Certs.junction43d_z 5 5 = true := by decide +kernel
private theorem junction43d_v3 : validPairs (full mono_junction43d) 43 Certs.junction43d_z 10 9 = true := by decide +kernel
private theorem junction43d_v4 : validPairs (full mono_junction43d) 43 Certs.junction43d_z 19 24 = true := by decide +kernel
private theorem junction43d_vh : validHead (full mono_junction43d) 43 Certs.junction43d_z = true := by decide +kernel
private theorem junction43d_vp : validPairs (full mono_junction43d) 43 Certs.junction43d_z 0 43 = true := by
  have h := pairs_append junction43d_v0 rfl (pairs_append junction43d_v1 rfl (pairs_append junction43d_v2 rfl (pairs_append junction43d_v3 rfl junction43d_v4)))
  exact h
private theorem junction43d_avoid : avoidForest (full mono_junction43d) Certs.junction43d_z 88 (full mono_junction43d).extCtx (fun _ i => Certs.junction43d_z.W i) 0 0 fold_junction43d ((full mono_junction43d).energy fold_junction43d + 380) = true := by decide +kernel
private theorem junction43d_valid : validCheck (full mono_junction43d) mono_junction43d.length Certs.junction43d_z = true := valid_of_parts junction43d_vh junction43d_vp
private theorem junction43d_c0 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 0 4 = true := by decide +kernel
private theorem junction43d_c1 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 4 4 = true := by decide +kernel
private theorem junction43d_c2 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 8 4 = true := by decide +kernel
private theorem junction43d_c3 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 12 4 = true := by decide +kernel
private theorem junction43d_c4 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 16 4 = true := by decide +kernel
private theorem junction43d_c5 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 20 5 = true := by decide +kernel
private theorem junction43d_c6 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 25 6 = true := by decide +kernel
private theorem junction43d_c7 : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 31 12 = true := by decide +kernel
private theorem junction43d_cross : crossPairs (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) mono_junction43d.length Certs.junction43d_d 0 mono_junction43d.length = true := by
  have h := cross_append junction43d_c0 rfl (cross_append junction43d_c1 rfl (cross_append junction43d_c2 rfl (cross_append junction43d_c3 rfl (cross_append junction43d_c4 rfl (cross_append junction43d_c5 rfl (cross_append junction43d_c6 rfl junction43d_c7))))))
  exact h
private theorem junction43d_l0 : crossLoops mono_junction43d (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 1 10 = true := by decide +kernel
private theorem junction43d_l1 : crossLoops mono_junction43d (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 11 10 = true := by decide +kernel
private theorem junction43d_l2 : crossLoops mono_junction43d (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) 43 Certs.junction43d_d 21 22 = true := by decide +kernel
private theorem junction43d_loops : crossLoops mono_junction43d (unpack 6537335136579877467489704) (unpack 505801807237461896069018421419985771684293801051560) mono_junction43d.length Certs.junction43d_d 1 (mono_junction43d.length - 1) = true := by
  have h := loops_append junction43d_l0 rfl (loops_append junction43d_l1 rfl junction43d_l2)
  exact h
private theorem junction43d_rows : extRows mono_junction43d mono_junction43d.length Certs.junction43d_d = true := by decide +kernel
private theorem junction43d_outer : crossOuter mono_junction43d mono_junction43d.length Certs.junction43d_d = true := by decide +kernel
private theorem junction43d_u0 : upperPairs (full mono_junction43d) 43 Certs.junction43d_mc 0 3 = true := by decide +kernel
private theorem junction43d_u1 : upperPairs (full mono_junction43d) 43 Certs.junction43d_mc 3 4 = true := by decide +kernel
private theorem junction43d_u2 : upperPairs (full mono_junction43d) 43 Certs.junction43d_mc 7 6 = true := by decide +kernel
private theorem junction43d_u3 : upperPairs (full mono_junction43d) 43 Certs.junction43d_mc 13 30 = true := by decide +kernel
private theorem junction43d_upper : upperPairs (full mono_junction43d) mono_junction43d.length Certs.junction43d_mc 0 mono_junction43d.length = true := by
  have h := upper_append junction43d_u0 rfl (upper_append junction43d_u1 rfl (upper_append junction43d_u2 rfl junction43d_u3))
  exact h

/-- Exact energy, unique optimum with a gap of 3.8 kcal/mol. -/
theorem junction43d_unique : energy mono_junction43d fold_junction43d = -3310 ∧ UniqueMFE mono_junction43d fold_junction43d 380 := ⟨by decide +kernel, unique_of_parts (by decide +kernel) junction43d_vh junction43d_vp junction43d_avoid⟩

theorem junction43d_prob : (9906 : ℝ) / 10000 ≤ P fold_junction43d mono_junction43d := by
  have h := prob_of_parts (L := full mono_junction43d) (n := mono_junction43d.length) (T := fold_junction43d) (p := 9906) (q := 10000) (c := Certs.junction43d_mc) (by decide +kernel) junction43d_upper (by decide +kernel)
  exact_mod_cast h

/-- Every structure of two copies with a pair between the strands has energy at least `2 E(T) - 520`. -/
theorem junction43d_gap : DimerGap mono_junction43d fold_junction43d (-520) :=
  gap_of_checks (d := Certs.junction43d_d) (by decide +kernel) (by decide +kernel) junction43d_valid junction43d_rows junction43d_cross junction43d_outer junction43d_loops (by decide +kernel)

/-- **A three-way junction, 43 nt**: `P ≥ 99.06 %` as a single strand.  At every strand concentration up to 1 µmol/l every dimer structure is at least 3.31 kcal/mol above two monomers. -/
theorem junction43d_antidimer : (9906 : ℝ) / 10000 ≤ P fold_junction43d mono_junction43d ∧ AntiDimerAt micromolar mono_junction43d fold_junction43d 331 :=
  ⟨junction43d_prob, antidimer_of_gap junction43d_gap (by norm_num)⟩

end Frontiers
