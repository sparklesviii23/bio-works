"""Exploratory human expression axes, representing abundance, without assumed metabolic flux."""

from common import *

AXES = {
    "seven": S,
    "circulating_matrix": ["LTBP2", "COL6A3", "COL18A1", "TNC"],
    "natriuretic": N,
    "fatty_acid": ["CPT1B", "CPT2", "ACADM", "ACADVL", "HADHA", "HADHB"],
    "respiratory": ["NDUFS1", "NDUFS2", "SDHA", "SDHB", "UQCRC1", "COX4I1", "ATP5F1A"],
    "glycolysis": ["HK2", "PFKP", "ALDOA", "GAPDH", "ENO1", "PKM", "LDHA"],
    "glutamine": ["GLS", "GLUL", "GLUD1", "SLC1A5"],
    "iron": ["TFRC", "FTH1", "FTL", "SLC40A1", "HMOX1"],
    "dynamics": ["DNM1L", "FIS1", "MFN1", "MFN2", "OPA1"],
    "lipid_peroxide_defense": ["GPX4", "SLC7A11", "GCLC", "GCLM", "AIFM2"],
    "fibroblast": F,
    "myocyte": K,
    "endothelial": E,
}
focus = list(
    dict.fromkeys(
        sum(AXES.values(), [])
        + [
            "CA1",
            "TGFBI",
            "POSTN",
            "THBS1",
            "CXCL12",
            "KLF2",
            "BIRC3",
            "ENG",
            "ACVRL1",
            "BMPR2",
            "GDF2",
            "BMP10",
            "ID1",
            "ID2",
            "ID3",
        ]
    )
)
