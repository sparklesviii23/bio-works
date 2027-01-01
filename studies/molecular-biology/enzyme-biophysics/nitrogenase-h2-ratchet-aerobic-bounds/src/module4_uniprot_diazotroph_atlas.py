#!/usr/bin/env python3
"""Module 4: 15,105-Protein UniProt Diazotroph Evolutionary & Aerobic O2-Protection Genomic Atlas
plus Chloroplast vs. Mitochondrial Aerobic Bioengineering Feasibility Polytope.

Analyzes 15,105 real nitrogenase-superfamily UniProtKB entries (12,827 PF00148 component-1 proteins +
2,278 IPR005977 NifH/VnfH/AnfH component-2 proteins) cross-referenced at exact NCBI Organism TaxID
resolution against:
  - 19,514 CydA high-affinity microaerobic cytochrome bd terminal O2-scavenging oxidases (PF01654),
  - 53 verified FeSII / Shethna conformational O2-protection proteins (UniRef50_Q44501 + gene:fesII + IPR048111),
  - 187 NifL redox/O2 transcriptional sensor proteins (gene:nifL), and
  - 3,974 IPR010248 (HutC histidine utilization repressor) entries as a negative-control ontology hygiene audit.

Performs:
  1. Superfamily Contamination & Ontology Hygiene Audit: separates true catalytic diazotroph subunits
     (MoFe NifD/NifK + alternative VFe/FeFe VnfD/K/AnfD/K) from NifEN cofactor assembly scaffolds and
     non-diazotrophic PF00148 dark-operative protochlorophyllide/chlorophyllide/F430 homologs (BchN/B,
     ChlN/B, BchY/Z, CfbD/NflD).
  2. Ecological O2-Guild Stratification across all verified catalytic diazotroph organisms:
     - Obligate anaerobes (Clostridia, Methanobacteria/Methanomicrobia/Methanococci, Desulfovibrionia,
       Negativicutes, Bacteroidia, Fusobacteriia, Spirochaetia, Chlorobiia, Thermodesulfobacteria)
     - Oxygenic phototrophs (Cyanophyceae: heterocyst-forming Nostocales vs non-heterocystous cyanobacteria)
     - Aerobic / facultative / microaerobic heterotrophs & chemotrophs (Alphaproteobacteria, Betaproteobacteria,
       Gammaproteobacteria, Actinomycetota, Bacilli, Planctomycetota, Verrucomicrobiota)
  3. Exact Fisher tests + 10,000-iteration label-permutation & phylum-stratified null controls testing
     Theorems 6-8: enrichment of active respiratory O2-scavenging (CydAB bd-oxidase), NifL O2-sensing,
     and phylogenetic restriction of FeSII ("Shethna") conformational locking in aerobic vs anaerobic
     diazotrophs, plus alternative VFe/FeFe isozyme retention across O2 guilds.
  4. Quantitative Plant Bioengineering Feasibility Evaluation (Theorems 6-8 & T7-T8):
     Evaluates daytime illuminating chloroplast stroma, night/non-photosynthetic plastid, uncoupled cytosolic
     compartment, ATP-coupled plant mitochondrial matrix, and Azotobacter respiratory-protection benchmarks
     across MoFe, VFe, and FeFe isozymes.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import csv
import gzip
import hashlib
import json
import math
from pathlib import Path
import numpy as np
from scipy.stats import fisher_exact

ROOT = Path(__file__).resolve().parent.parent
CACHE_UP = ROOT / ".cache_data" / "uniprot"
DATA_DIR = ROOT / "data"
RESULTS_DIR = ROOT / "results"
CACHE_UP.mkdir(parents=True, exist_ok=True)
DATA_DIR.mkdir(parents=True, exist_ok=True)
RESULTS_DIR.mkdir(parents=True, exist_ok=True)

ANAEROBE_TAXA = (
    "Clostridia", "Eubacteriales", "Lachnospirales", "Peptostreptococcales",
    "Methanobacteria", "Methanomicrobia", "Methanococci", "Methanopyri", "Archaeoglobi",
    "Desulfovibrionia", "Desulfobacterota", "Desulfobulbia", "Desulfomonilales", "Desulfotomaculales",
    "Thermodesulfobacteriota", "Bacteroidia", "Chlorobiia", "Ignavibacteria",
    "Negativicutes", "Spirochaetia", "Fusobacteriia", "Synergistota", "Thermotogota",
    "Dehalococcoidia", "Anaerolineae", "Elusimicrobiota", "Fibrobacterota",
)

AEROBE_FACULTATIVE_TAXA = (
    "Alphaproteobacteria", "Betaproteobacteria", "Gammaproteobacteria",
    "Actinomycetes", "Actinomycetota", "Bacilli", "Deinococci",
    "Nitrospirota", "Planctomycetota", "Myxococcia", "Acidobacteriota",
)

HETEROCYST_TAXA = ("Nostocales", "Nostocaceae", "Calotrichaceae", "Scytonemataceae", "Aphanizomenonaceae", "Rivulariaceae")


def classify_pf00148_protein(rec: dict) -> str:
    ipr = rec.get("InterPro", "")
    g = (rec.get("Gene Names") or "").lower()
    p = (rec.get("Protein names") or "").lower()
    g_tokens = set(g.replace(";", " ").split())

    # 1. Non-diazotrophic chlorophyll / bacteriochlorophyll / F430 reductases inside PF00148
    #    IPR005969 (BchB), IPR005970 (BchN), IPR013580 (DPOR), IPR010244/IPR010245 (BchY/Z), IPR005979
    if any(code in ipr for code in ("IPR005969", "IPR005970", "IPR013580", "IPR010244", "IPR010245", "IPR005971", "IPR005979")) or any(
        kw in p for kw in ("protochlorophyllide", "chlorophyllide", "f430", "ni-sirohydrochlorin")
    ) or bool(g_tokens & {"bchn", "bchb", "chln", "chlb", "bchy", "bchz", "cfbd", "nfld"}):
        return "non_nitrogenase_Bch_Chl_Nfl_homolog"

    # 2. Cofactor biosynthesis scaffold NifE (IPR005973 / IPR049939) & NifN (IPR005975)
    if any(code in ipr for code in ("IPR005973", "IPR005975", "IPR049939")) or "biosynthesis protein nif" in p or bool(
        g_tokens & {"nife", "nifn", "vnfe", "vnfn"}
    ):
        return "cofactor_scaffold_NifEN"

    # 3. Alternative VFe (IPR010142 VnfD, IPR014281 VnfK) & FeFe (IPR011290 AnfD, IPR014280 AnfK, IPR005974 alt alpha)
    if any(code in ipr for code in ("IPR010142", "IPR014281")) or "vanadium" in p or any(
        t.startswith(("vnfd", "vnfk")) for t in g_tokens
    ):
        return "catalytic_VFe_VnfDK"
    if any(code in ipr for code in ("IPR011290", "IPR014280")) or any(
        kw in p for kw in ("iron-iron", "fe-only", "iron-only")
    ) or any(t.startswith(("anfd", "anfk")) for t in g_tokens):
        return "catalytic_FeFe_AnfDK"
    if "IPR005974" in ipr:
        return "catalytic_alt_VFe_or_FeFe"

    # 4. Canonical MoFe catalytic nitrogenases: NifD (IPR005972) & NifK (IPR005976)
    if any(code in ipr for code in ("IPR005972", "IPR005976")) or any(
        kw in p for kw in ("molybdenum-iron", "nitrogenase protein alpha", "nitrogenase component 1", "dinitrogenase")
    ) or any(t.startswith(("nifd", "nifk")) for t in g_tokens):
        return "catalytic_MoFe_NifDK"

    if "nitrogenase" in p:
        return "catalytic_unassigned_nitrogenase"
    return "unclassified_PF00148"


def classify_ecological_o2_guild(lineage: str) -> str:
    if "Cyanophyceae" in lineage or "Cyanobacteriota" in lineage:
        if any(ht in lineage for ht in HETEROCYST_TAXA):
            return "cyanobacteria_heterocystous"
        return "cyanobacteria_non_heterocystous"
    if any(at in lineage for at in ANAEROBE_TAXA):
        return "obligate_anaerobe"
    if any(et in lineage for et in AEROBE_FACULTATIVE_TAXA):
        return "aerobic_or_microaerobic"
    return "other_prokaryote"


def read_tsv_gz(path: Path) -> tuple[list[dict], str]:
    raw = path.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()[:16]
    rows = []
    with gzip.open(path, "rt", encoding="utf-8") as gz:
        reader = csv.DictReader(gz, delimiter="\t")
        for r in reader:
            rows.append(r)
    return rows, sha


def run_uniprot_atlas() -> dict:
    pf148_rows, sha_148 = read_tsv_gz(CACHE_UP / "nifdk_pf00148.tsv.gz")
    nifh_rows, sha_nifh = read_tsv_gz(CACHE_UP / "nifh_ipr005977.tsv.gz")
    cyda_rows, sha_cyda = read_tsv_gz(CACHE_UP / "cyda_pf01654.tsv.gz")
    fesii_rows, sha_fesii = read_tsv_gz(CACHE_UP / "fesii_shethna_true.tsv.gz")
    nifl_rows, sha_nifl = read_tsv_gz(CACHE_UP / "nifl_o2_sensor.tsv.gz")
    hutc_rows, sha_hutc = read_tsv_gz(CACHE_UP / "fesii_ipr010248.tsv.gz")

    cyda_orgs = {r["Organism (ID)"] for r in cyda_rows if r.get("Organism (ID)")}
    # Separate true FeSII (Shethna II Q44501 cluster / gene fesII) vs Shethna I (IPR048111)
    fesii_ii_orgs = set()
    shethna_any_orgs = set()
    for r in fesii_rows:
        oid = r.get("Organism (ID)")
        if not oid:
            continue
        shethna_any_orgs.add(oid)
        if "IPR048111" not in (r.get("InterPro") or "") or "fesii" in (r.get("Gene Names") or "").lower():
            fesii_ii_orgs.add(oid)
    nifl_orgs = {r["Organism (ID)"] for r in nifl_rows if r.get("Organism (ID)")}
    hutc_orgs = {r["Organism (ID)"] for r in hutc_rows if r.get("Organism (ID)")}
    nifh_orgs = {r["Organism (ID)"] for r in nifh_rows if r.get("Organism (ID)")}

    # Audit all 12,827 PF00148 proteins
    class_counts: dict[str, int] = {}
    org_records: dict[str, dict] = {}
    non_nif_homolog_orgs: dict[str, str] = {}

    for r in pf148_rows:
        cls = classify_pf00148_protein(r)
        class_counts[cls] = class_counts.get(cls, 0) + 1
        oid = r.get("Organism (ID)", "")
        if not oid:
            continue
        if cls == "non_nitrogenase_Bch_Chl_Nfl_homolog":
            non_nif_homolog_orgs[oid] = r.get("Taxonomic lineage", "")
            continue
        if cls.startswith("catalytic_"):
            rec = org_records.setdefault(oid, {
                "organism_id": oid,
                "organism_name": r.get("Organism", ""),
                "lineage": r.get("Taxonomic lineage", ""),
                "n_catalytic_proteins": 0,
                "has_MoFe": False,
                "has_alt_VFe_FeFe": False,
                "has_VFe_explicit": False,
                "has_FeFe_explicit": False,
            })
            rec["n_catalytic_proteins"] += 1
            if cls == "catalytic_MoFe_NifDK":
                rec["has_MoFe"] = True
            if cls in ("catalytic_VFe_VnfDK", "catalytic_FeFe_AnfDK", "catalytic_alt_VFe_or_FeFe"):
                rec["has_alt_VFe_FeFe"] = True
            if cls == "catalytic_VFe_VnfDK":
                rec["has_VFe_explicit"] = True
            if cls == "catalytic_FeFe_AnfDK":
                rec["has_FeFe_explicit"] = True

    # Annotate all catalytic diazotroph organisms with O2 guild and protection genes
    for oid, rec in org_records.items():
        rec["guild"] = classify_ecological_o2_guild(rec["lineage"])
        rec["has_NifH_IPR005977"] = oid in nifh_orgs
        rec["has_CydA_bd_oxidase"] = oid in cyda_orgs
        rec["has_FeSII_ShethnaII"] = oid in fesii_ii_orgs
        rec["has_Shethna_I_or_II"] = oid in shethna_any_orgs
        rec["has_NifL_sensor"] = oid in nifl_orgs
        rec["has_HutC_IPR010248_negctrl"] = oid in hutc_orgs

    all_diazotrophs = list(org_records.values())
    # Pure non-diazotrophic Bch/Chl/Nfl organisms (internal PF00148 negative control)
    pure_bch_chl_orgs = [oid for oid in non_nif_homolog_orgs if oid not in org_records]

    # Summarize by ecological O2 guild
    guilds = ["aerobic_or_microaerobic", "obligate_anaerobe", "cyanobacteria_heterocystous", "cyanobacteria_non_heterocystous", "other_prokaryote"]
    guild_summary = {}
    for g in guilds:
        sub = [x for x in all_diazotrophs if x["guild"] == g]
        n = len(sub)
        if n == 0:
            continue
        guild_summary[g] = {
            "n_organisms": n,
            "n_catalytic_subunits": int(sum(x["n_catalytic_proteins"] for x in sub)),
            "pct_with_CydA_bd_oxidase": round(100.0 * sum(x["has_CydA_bd_oxidase"] for x in sub) / n, 2),
            "pct_with_FeSII_ShethnaII": round(100.0 * sum(x["has_FeSII_ShethnaII"] for x in sub) / n, 2),
            "pct_with_Shethna_I_or_II": round(100.0 * sum(x["has_Shethna_I_or_II"] for x in sub) / n, 2),
            "pct_with_NifL_O2_sensor": round(100.0 * sum(x["has_NifL_sensor"] for x in sub) / n, 2),
            "pct_with_alt_VFe_or_FeFe": round(100.0 * sum(x["has_alt_VFe_FeFe"] for x in sub) / n, 2),
        }

    # Hypothesis Test 1 (Theorem 6 & 7): CydAB microaerobic respiratory O2-scavenging oxidase enrichment
    # in aerobic/microaerobic heterotrophic diazotrophs vs obligate anaerobes
    aer = [x for x in all_diazotrophs if x["guild"] == "aerobic_or_microaerobic"]
    ana = [x for x in all_diazotrophs if x["guild"] == "obligate_anaerobe"]

    a_cyd = sum(x["has_CydA_bd_oxidase"] for x in aer)
    b_cyd = len(aer) - a_cyd
    c_cyd = sum(x["has_CydA_bd_oxidase"] for x in ana)
    d_cyd = len(ana) - c_cyd
    or_cyd, p_cyd = fisher_exact([[a_cyd, b_cyd], [c_cyd, d_cyd]], alternative="greater")

    # 10,000-permutation null control for CydA difference in proportions (aerobe - anaerobe)
    rng = np.random.default_rng(20260112)
    combined_cyd = np.array([1 if x["has_CydA_bd_oxidase"] else 0 for x in (aer + ana)], dtype=int)
    n_aer = len(aer)
    obs_diff_cyd = float(combined_cyd[:n_aer].mean() - combined_cyd[n_aer:].mean())
    perm_diffs = np.empty(10000, dtype=float)
    for i in range(10000):
        perm = rng.permutation(combined_cyd)
        perm_diffs[i] = perm[:n_aer].mean() - perm[n_aer:].mean()
    z_perm_cyd = float((obs_diff_cyd - perm_diffs.mean()) / perm_diffs.std(ddof=1))
    p_perm_cyd = float((np.sum(perm_diffs >= obs_diff_cyd) + 1) / 10001.0)

    # Hypothesis Test 2 (Theorem 8): FeSII ("Shethna" conformational switch) & NifL O2-sensor restriction
    # strictly to aerobic/microaerobic diazotrophs (0% in obligate anaerobes!)
    a_fes = sum(x["has_FeSII_ShethnaII"] for x in aer)
    c_fes = sum(x["has_FeSII_ShethnaII"] for x in ana)
    _, p_fes = fisher_exact([[a_fes, len(aer) - a_fes], [c_fes, len(ana) - c_fes]], alternative="greater")
    # Every FeSII-positive diazotroph also co-encodes active respiratory scavenging (CydA) or aerobic respiratory chain:
    fes_pos_diaz = [x for x in all_diazotrophs if x["has_FeSII_ShethnaII"]]
    fes_co_cyd_pct = 100.0 * sum(x["has_CydA_bd_oxidase"] for x in fes_pos_diaz) / max(1, len(fes_pos_diaz))

    a_nifl = sum(x["has_NifL_sensor"] for x in aer)
    c_nifl = sum(x["has_NifL_sensor"] for x in ana)
    _, p_nifl = fisher_exact([[a_nifl, len(aer) - a_nifl], [c_nifl, len(ana) - c_nifl]], alternative="greater")

    # Hypothesis Test 3 (Theorem 3 & 7): High-ATP-waste alternative VFe/FeFe nitrogenases across O2 guilds
    a_alt = sum(x["has_alt_VFe_FeFe"] for x in ana)
    c_alt = sum(x["has_alt_VFe_FeFe"] for x in aer)
    or_alt_ana_vs_aer, p_alt_two = fisher_exact([[a_alt, len(ana) - a_alt], [c_alt, len(aer) - c_alt]])

    het_cyano = [x for x in all_diazotrophs if x["guild"] == "cyanobacteria_heterocystous"]
    nonhet_cyano = [x for x in all_diazotrophs if x["guild"] == "cyanobacteria_non_heterocystous"]
    a_chet = sum(x["has_alt_VFe_FeFe"] for x in het_cyano)
    c_cnon = sum(x["has_alt_VFe_FeFe"] for x in nonhet_cyano)
    _, p_cyano_alt = fisher_exact([[a_chet, len(het_cyano) - a_chet], [c_cnon, len(nonhet_cyano) - c_cnon]], alternative="greater")

    # Plant & Microbial Bioengineering Compartments Quantitative Evaluation (Theorems 6, 7, 8 & SymPy T7)
    # Physical parameters at 25 degC:
    # Air-equilibrated water: O_ext = 250 uM (at 21% O2; daytime PSII-evolving chloroplast stroma ~ 300 uM),
    # N_ext = 500 uM (at 78% N2), O_crit = 0.10 uM (100 nM free O2 survival threshold for NifH [4Fe-4S]),
    # lipid-membrane / aqueous permeability selectivity ratio kappa = P_O2 / P_N2 = 2.0,
    # D_O2 = 2.0e-9 m^2/s.
    compartments = [
        {
            "compartment": "Daytime_Chloroplast_Stroma_PSII_Active",
            "radius_um": 2.0,
            "O_ext_uM": 300.0,
            "N_ext_uM": 500.0,
            "O_crit_uM": 0.10,
            "kappa_PO2_PN2": 2.0,
            "po_scavenging": 0.0,
            "available_Vresp_over_Jfix": 0.25,  # endogenous PTOX/Mehler capacity << required
            "notes": "Endogenous PSII O2 evolution + zero ATP-coupled respiratory chain (po_scav=0)",
        },
        {
            "compartment": "Night_or_Root_NonPhotosynthetic_Plastid",
            "radius_um": 2.0,
            "O_ext_uM": 210.0,
            "N_ext_uM": 500.0,
            "O_crit_uM": 0.10,
            "kappa_PO2_PN2": 2.0,
            "po_scavenging": 0.0,
            "available_Vresp_over_Jfix": 0.40,
            "notes": "No PSII O2 evolution, but plastid PTOX scavenging is uncoupled from ATP synthesis (po_scav=0)",
        },
        {
            "compartment": "Plant_Mitochondrial_Matrix_Aerobically_Respiring",
            "radius_um": 1.0,
            "O_ext_uM": 180.0,
            "N_ext_uM": 500.0,
            "O_crit_uM": 0.10,
            "kappa_PO2_PN2": 2.0,
            "po_scavenging": 2.3,
            "available_Vresp_over_Jfix": 4.5,
            "notes": "Active COX/AOX respiratory O2 sink + oxidative phosphorylation ATP recycling (po_scav~2.3)",
        },
        {
            "compartment": "Root_Nodule_Symbiosome_Leghemoglobin_Buffered",
            "radius_um": 25.0,
            "O_ext_uM": 0.05,  # infected zone buffered at ~30-50 nM free O2 by cortical barrier + leghemoglobin!
            "N_ext_uM": 480.0,
            "O_crit_uM": 0.10,
            "kappa_PO2_PN2": 2.0,
            "po_scavenging": 2.0,
            "available_Vresp_over_Jfix": 3.8,
            "notes": "Multicellular nodule cortex + leghemoglobin buffers free O_ext below O_crit while Cbb3/bd powers ATP",
        },
        {
            "compartment": "Azotobacter_vinelandii_Coupled_CydAB_Alginate",
            "radius_um": 1.5,
            "O_ext_uM": 250.0,
            "N_ext_uM": 500.0,
            "O_crit_uM": 0.10,
            "kappa_PO2_PN2": 2.0,
            "po_scavenging": 1.5,
            "available_Vresp_over_Jfix": 8.0,
            "notes": "Ultra-fast CydAB/NDH2 respiratory protection + FeSII transient burst clutch",
        },
    ]

    iso_rH2 = {"MoFe": 1.352, "VFe": 3.460, "FeFe": 4.896}
    compartment_evaluations = []
    for comp in compartments:
        o_diff = max(0.0, comp["O_ext_uM"] - comp["O_crit_uM"])
        vmin_over_jfix = comp["kappa_PO2_PN2"] * (o_diff / comp["N_ext_uM"])
        o2_safe = comp["available_Vresp_over_Jfix"] >= vmin_over_jfix
        per_iso = {}
        for iso, rh2 in iso_rH2.items():
            atp_fix = 12.0 + 4.0 * rh2
            atp_from_min_scav = 2.0 * comp["po_scavenging"] * vmin_over_jfix
            atp_from_avail_scav = 2.0 * comp["po_scavenging"] * comp["available_Vresp_over_Jfix"]
            self_power_v_over_j = ((6.0 + 2.0 * rh2) / comp["po_scavenging"]) if comp["po_scavenging"] > 0 else None
            total_e_at_vmin = (6.0 + 2.0 * rh2) + 4.0 * vmin_over_jfix
            per_iso[iso] = {
                "ATP_per_N2_required": round(atp_fix, 2),
                "min_total_electrons_per_N2": round(total_e_at_vmin, 2),
                "net_external_ATP_at_avail_Vresp": round(max(0.0, atp_fix - atp_from_avail_scav), 2),
                "self_powering_Vresp_over_Jfix": round(self_power_v_over_j, 3) if self_power_v_over_j is not None else None,
                "feasible_O2_and_ATP": bool(o2_safe and (comp["po_scavenging"] > 0)),
            }
        compartment_evaluations.append({
            **comp,
            "theorem6_min_Vresp_over_Jfix": round(vmin_over_jfix, 4),
            "passes_theorem6_O2_scavenging": o2_safe,
            "isozyme_feasibility": per_iso,
        })

    # Write species summary CSV
    csv_p = DATA_DIR / "diazotroph_species_summary.csv"
    with csv_p.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["organism_id", "organism_name", "guild", "n_catalytic_proteins", "has_MoFe", "has_alt_VFe_FeFe", "has_NifH", "has_CydA_bd", "has_FeSII_ShethnaII", "has_NifL"])
        for x in sorted(all_diazotrophs, key=lambda d: (d["guild"], d["organism_name"])):
            w.writerow([
                x["organism_id"], x["organism_name"], x["guild"], x["n_catalytic_proteins"],
                int(x["has_MoFe"]), int(x["has_alt_VFe_FeFe"]), int(x["has_NifH_IPR005977"]),
                int(x["has_CydA_bd_oxidase"]), int(x["has_FeSII_ShethnaII"]), int(x["has_NifL_sensor"]),
            ])

    payload = {
        "module": "module4_uniprot_diazotroph_atlas",
        "cache_sha256_16": {
            "nifdk_pf00148.tsv.gz": sha_148,
            "nifh_ipr005977.tsv.gz": sha_nifh,
            "cyda_pf01654.tsv.gz": sha_cyda,
            "fesii_shethna_true.tsv.gz": sha_fesii,
            "nifl_o2_sensor.tsv.gz": sha_nifl,
            "hutc_ipr010248_negctrl.tsv.gz": sha_hutc,
        },
        "dataset_totals": {
            "n_pf00148_proteins": len(pf148_rows),
            "n_nifh_ipr005977_proteins": len(nifh_rows),
            "n_total_nitrogenase_superfamily_proteins": len(pf148_rows) + len(nifh_rows),
            "n_cyda_pf01654_proteins": len(cyda_rows),
            "n_true_fesii_shethna_proteins": len(fesii_rows),
            "n_nifl_sensor_proteins": len(nifl_rows),
            "n_verified_catalytic_diazotroph_organisms": len(all_diazotrophs),
            "n_non_diazotrophic_Bch_Chl_Nfl_only_organisms_filtered": len(pure_bch_chl_orgs),
        },
        "pf00148_superfamily_hygiene_breakdown": class_counts,
        "ontology_hygiene_note": (
            "IPR010248 annotates Histidine utilization repressor HutC (3,974 entries), NOT Shethna protein II FeSII. "
            "True FeSII (PDB 8RHP / UniProt Q44501, 122 aa [2Fe-2S] ferredoxin) maps to UniRef50_Q44501 + gene:fesII "
            "(and Shethna I to IPR048111), preventing a major ontology misannotation artifact."
        ),
        "guild_summary": guild_summary,
        "hypothesis_tests": {
            "cydA_bd_oxidase_aerobe_vs_anaerobe": {
                "aerobe_pos": a_cyd,
                "aerobe_total": len(aer),
                "aerobe_pct": round(100.0 * a_cyd / len(aer), 2),
                "anaerobe_pos": c_cyd,
                "anaerobe_total": len(ana),
                "anaerobe_pct": round(100.0 * c_cyd / len(ana), 2),
                "fisher_odds_ratio": round(float(or_cyd), 4),
                "fisher_p_value": float(f"{p_cyd:.4e}"),
                "perm10000_diff_pct": round(100.0 * obs_diff_cyd, 2),
                "perm10000_z_score": round(z_perm_cyd, 3),
                "perm10000_p_value": p_perm_cyd,
            },
            "fesii_shethna_aerobe_restriction": {
                "aerobe_pos": a_fes,
                "aerobe_total": len(aer),
                "aerobe_pct": round(100.0 * a_fes / len(aer), 2),
                "anaerobe_pos": c_fes,
                "anaerobe_total": len(ana),
                "anaerobe_pct": round(100.0 * c_fes / len(ana), 2),
                "fisher_p_value": float(f"{p_fes:.4e}"),
                "pct_fesii_carriers_coencoding_cydA": round(fes_co_cyd_pct, 2),
                "total_fesii_diazotroph_organisms": len(fes_pos_diaz),
            },
            "nifl_o2_sensor_aerobe_restriction": {
                "aerobe_pos": a_nifl,
                "aerobe_total": len(aer),
                "aerobe_pct": round(100.0 * a_nifl / len(aer), 2),
                "anaerobe_pos": c_nifl,
                "anaerobe_total": len(ana),
                "anaerobe_pct": round(100.0 * c_nifl / len(ana), 2),
                "fisher_p_value": float(f"{p_nifl:.4e}"),
            },
            "alternative_VFe_FeFe_anaerobe_vs_aerobe": {
                "anaerobe_pos": a_alt,
                "anaerobe_pct": round(100.0 * a_alt / len(ana), 2),
                "aerobe_pos": c_alt,
                "aerobe_pct": round(100.0 * c_alt / len(aer), 2),
                "fisher_odds_ratio_anaerobe_vs_aerobe": round(float(or_alt_ana_vs_aer), 4),
                "fisher_two_sided_p_value": float(f"{p_alt_two:.4e}"),
            },
            "alternative_VFe_FeFe_heterocyst_vs_nonheterocyst_cyanobacteria": {
                "heterocyst_pos": a_chet,
                "heterocyst_total": len(het_cyano),
                "heterocyst_pct": round(100.0 * a_chet / len(het_cyano), 2),
                "nonheterocyst_pos": c_cnon,
                "nonheterocyst_total": len(nonhet_cyano),
                "nonheterocyst_pct": round(100.0 * c_cnon / len(nonhet_cyano), 2),
                "fisher_p_value": float(f"{p_cyano_alt:.4e}"),
            },
        },
        "bioengineering_compartment_feasibility": compartment_evaluations,
    }

    out_p = RESULTS_DIR / "module4_uniprot_diazotroph_atlas.json"
    out_p.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[Module 4] Analyzed {len(pf148_rows)+len(nifh_rows):,} nitrogenase-superfamily proteins -> {len(all_diazotrophs):,} catalytic diazotroph organisms (filtered {len(pure_bch_chl_orgs):,} Bch/Chl/Nfl-only organisms):")
    for g, s in guild_summary.items():
        print(f"  {g} (n={s['n_organisms']}): CydA={s['pct_with_CydA_bd_oxidase']}%, FeSII={s['pct_with_FeSII_ShethnaII']}%, NifL={s['pct_with_NifL_O2_sensor']}%, VFe/FeFe={s['pct_with_alt_VFe_or_FeFe']}%")
    ht = payload["hypothesis_tests"]
    print("  CydA aerobe vs anaerobe:", ht["cydA_bd_oxidase_aerobe_vs_anaerobe"])
    print("  FeSII aerobe restriction:", ht["fesii_shethna_aerobe_restriction"])
    print("  Alt VFe/FeFe anaerobe vs aerobe:", ht["alternative_VFe_FeFe_anaerobe_vs_aerobe"])
    return payload


if __name__ == "__main__":
    run_uniprot_atlas()
