"""Lean certificates from the saved decision trees (results/*.tree).   Author: Pomirleanu Vlad-Andrei
   gen_lean_certs.py [OUTDIR]        writes formal/Motif/NAME.lean for the jobs below (or the same files in OUTDIR)
The export itself is methods/joint_motif_refuter/lean_export.py.  Deterministic: the files are reproduced byte for byte."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, os.path.join(ROOT, "methods", "joint_motif_refuter"))
from lean_export import module
JOBS = [("P78V1", "Eterna100 #78 (Mat - Lot 2-2 B), V1 structure: no design in the Full Turner 2004 model.", "p78_V1", True), ("P91V1", "Eterna100 #91 (Thunderbolt), V1 structure: no design in the Full Turner 2004 model.", "p91_V1", True),
        ("P97V1", "Eterna100 #97 (Hoglafractal), V1 structure: no design in the Full Turner 2004 model.", "p97_V1", True), ("P100V1", "Eterna100 #100 (Teslagon), V1 structure: no design in the Full Turner 2004 model.", "p100_V1", False),
        ("P87V2", "Eterna100 #87 (Cat's Toy 2), V2 structure: no design in the Full Turner 2004 model.", "p87_V2", False),
        ("NatTRNA", "Mitochondrial tRNA-Ser(GCU) of Aedes albopictus (ArchiveII, tdbR00000399): no design in the Full Turner 2004 model.", "nat_tRNA", True),
        ("Nat5S", "5S rRNA of Lactococcus lactis (ArchiveII, 5s_Lactococcus-lactis-2): no design in the Full Turner 2004 model.", "nat_5S", False),
        ("NatSRP", "SRP RNA of Clostridium kluyveri (ArchiveII, srp_Clos.kluy._CP000673): no design in the Full Turner 2004 model.", "nat_SRP", False)]
if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "formal", "Motif")
    for name, title, k, strict in JOBS:
        text, info = module(name, title, open(f"{ROOT}/data/{k}.ss").read().strip(), open(f"{ROOT}/results/{k}.tree").read(), strict, f"results/{k}.tree")
        open(os.path.join(out, name + ".lean"), "w").write(text); print(name, "leaves %d, rivals %d, records %d, letter combinations to evaluate %d" % info)
