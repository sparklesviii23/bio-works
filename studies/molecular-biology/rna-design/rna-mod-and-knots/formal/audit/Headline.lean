/-
Axiom audit of the headline theorems (run by verify_all.sh).
Author: Pomirleanu Vlad-Andrei
-/
import Modified.Separations
import Modified.Rescue
import Modified.Impossibility
import Modified.InfiniteFamily
import ComplexKnots.Designs
import ComplexKnots.Impossibility
import NonCanonical.Separations
import NonCanonical.Designs
import NonCanonical.Impossibility

-- M1, M2
#print axioms Modified.m1_global_m1Psi
#print axioms Modified.m1a_turner
#print axioms Modified.m1b_turner
#print axioms Modified.m2_inosine_switch
#print axioms Modified.m2_m6A_switch
-- M3
#print axioms Modified.m3_rescue_p67
#print axioms Modified.p67_m1Psi
#print axioms Modified.p67_m6A
#print axioms Modified.p67_inosine
#print axioms Modified.p67_all
-- M4
#print axioms Modified.m4_undesignable
#print axioms Modified.m4_example
-- M5
#print axioms Modified.m5_U
#print axioms Modified.m5_m1Psi
#print axioms Modified.m5_ddG
-- K1, K2
#print axioms ComplexKnots.k1_kissing
#print axioms ComplexKnots.k2_enclosed
#print axioms ComplexKnots.k2_inner_hairpin
#print axioms ComplexKnots.k2_designable
-- K3
#print axioms ComplexKnots.kiss_short_stems
#print axioms ComplexKnots.kiss26_negative
#print axioms ComplexKnots.kiss26_undesignable
-- NC1, NC2, NC3
#print axioms NonCanonical.nc1_two_way
#print axioms NonCanonical.nc2_modules
#print axioms NonCanonical.nc2_tandemGA
#print axioms NonCanonical.nc2_kinkTurn
#print axioms NonCanonical.nc3_typed
#print axioms NonCanonical.nc3_floppy
#print axioms NonCanonical.nc3_sharp
