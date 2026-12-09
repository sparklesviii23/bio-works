/- Axioms of the headline theorems.  Author: Pomirleanu Vlad-Andrei -/
import Motif.P78V1
import Motif.P91V1
import Motif.P97V1
import Motif.P100V1
import Motif.P87V2
import Motif.NatTRNA
import Motif.Nat5S
import Motif.NatSRP
open Motif
-- what the theorems say
#check @exists_rival
#check @never_mfe
#check @never_unique
#check @P78V1.target_never_mfe
#check @P91V1.target_never_mfe
#check @P97V1.target_never_mfe
#check @P100V1.target_never_unique
#check @P87V2.target_never_unique
#check @NatTRNA.target_never_mfe
#check @Nat5S.target_never_unique
#check @NatSRP.target_never_unique
-- which axioms they use
#print axioms place_energy
#print axioms exists_rival
#print axioms never_mfe
#print axioms never_unique
#print axioms P78V1.motif_never_mfe
#print axioms P78V1.target_never_mfe
#print axioms P91V1.motif_never_mfe
#print axioms P91V1.target_never_mfe
#print axioms P97V1.motif_never_mfe
#print axioms P97V1.target_never_mfe
#print axioms P100V1.motif_never_unique
#print axioms P100V1.target_never_unique
#print axioms P78V1.target_undesignable
#print axioms P91V1.target_undesignable
#print axioms P97V1.target_undesignable
#print axioms P100V1.target_undesignable
#print axioms P87V2.motif_never_unique
#print axioms P87V2.target_never_unique
#print axioms P87V2.target_undesignable
#print axioms NatTRNA.motif_never_mfe
#print axioms NatTRNA.target_never_mfe
#print axioms Nat5S.motif_never_unique
#print axioms Nat5S.target_never_unique
#print axioms NatSRP.motif_never_unique
#print axioms NatSRP.target_never_unique
