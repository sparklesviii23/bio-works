# Energy model

`Turner/` and `FullTurner/` contain the Lean definition of the nearest-neighbor energy model with the Turner 2004 parameters, dangling ends as in ViennaRNA's `-d2`, and the limit of 30 unpaired sites in bulges and internal loops. The seven files were written for an earlier project by the same author and are used here without change. `VENDORED.sha256` records their checksums, and those of the parameter file and of the C++ reference engine; `verify_all.sh` checks them.

`data/vienna/rna_turner2004.par` is the parameter file of ViennaRNA 2.8.0. Its numbers are the same as in version 2.6.4. `tools/check_full_params.py` compares all 12,849 entries of the Lean tables with this file; `tools/gen_full_tables.py` generated them. No Mathlib is needed.
