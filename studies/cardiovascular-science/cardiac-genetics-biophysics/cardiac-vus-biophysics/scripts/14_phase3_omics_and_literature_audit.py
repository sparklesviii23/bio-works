#!/usr/bin/env python3
"""
Phase 3 Data Synthesis:
  1. GTEx v10 & v8 Human Heart Left Ventricle / Atrial Appendage expression + cis-eQTL architecture
  2. ENCODE GRCh38 cardiac cCRE (promoter/enhancer/CTCF) regulatory landscape across MYH7, MYBPC3, SCN5A
  3. Open Targets disease modifier & GWAS study landscape (HCM, DCM, Brugada, Long QT)
  4. Europe PMC open-access literature evidence on:
       - Discordant monozygotic (identical) twins in HCM / Brugada / LQTS
       - Stochastic transcriptional bursting & contractile imbalance (Kraft/Montag/Brenner)
       - Genetic modifiers, epistasis, clonal hematopoiesis (CHIP), and epigenetic drift
"""
import json
import os

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
D3 = f"{PROJ}/data/phase3"
R3 = f"{PROJ}/results/phase3"
os.makedirs(R3, exist_ok=True)

# 1. GTEx v10 vs v8 expression + cis-eQTLs
with open("/tmp/gtex_ids_v10.json") as f:
    id_map_v10 = {x["gencode_id"]: x["gene_symbol"] for x in json.load(f)}
with open("/tmp/gtex_ids_v8.json") as f:
    id_map_v8 = {x["gencode_id"]: x["gene_symbol"] for x in json.load(f)}
with open("/tmp/gtex_expr_v10.json") as f:
    ev10 = json.load(f)
with open("/tmp/gtex_expr_v8.json") as f:
    ev8 = json.load(f)
with open(f"{D3}/gtex_core8_eqtl_summary.json") as f:
    eqtl_sum = json.load(f)

tpm_tbl = {}
for r in ev10:
    sym = id_map_v10.get(r["gencodeId"], r["gencodeId"])
    tpm_tbl.setdefault(sym, {})[r["tissueSiteDetailId"] + "_v10"] = round(r["median"], 2)
for r in ev8:
    sym = id_map_v8.get(r["gencodeId"], r["gencodeId"])
    tpm_tbl.setdefault(sym, {})[r["tissueSiteDetailId"] + "_v8"] = round(r["median"], 2)

print("=== 1. GTEx v10 vs v8 HEART EXPRESSION (MEDIAN TPM) ===")
for sym in sorted(tpm_tbl, key=lambda s: -tpm_tbl[s].get("Heart_Left_Ventricle_v10", 0)):
    v = tpm_tbl[sym]
    lv10 = v.get("Heart_Left_Ventricle_v10", 0)
    lv8 = v.get("Heart_Left_Ventricle_v8", 0)
    aa10 = v.get("Heart_Atrial_Appendage_v10", 0)
    aa8 = v.get("Heart_Atrial_Appendage_v8", 0)
    eq_n = eqtl_sum[sym]["n_eqtl_lv"] if sym in eqtl_sum else "-"
    print(f"  {sym:8s} | LV v10={lv10:8.2f} (v8={lv8:8.2f}) | AA v10={aa10:8.2f} (v8={aa8:8.2f}) | LV cis-eQTLs={eq_n}")

# Inspect top SCN5A & LMNA LV eQTLs
print("\n=== 2. GTEx v10 SIGNIFICANT LV cis-eQTL DETAILS (SCN5A & LMNA) ===")
for g in ["SCN5A", "LMNA", "PKP2", "TNNT2"]:
    with open(f"/tmp/gtex_eqtl_{g}_v10.json") as f:
        eq = json.load(f)
    rows = eq if isinstance(eq, list) else eq.get("data", [])
    rows_sorted = sorted(rows, key=lambda r: r.get("pValue", 1.0))
    print(f"  {g}: total heart eQTLs={len(rows)}")
    for r in rows_sorted[:4]:
        print(f"    {r.get('tissueSiteDetailId'):23s} | {r.get('snpId') or r.get('variantId'):18s} | {r.get('variantId')} | NES={r.get('nes'):+.3f} | p={r.get('pValue'):.2e}")

# 3. ENCODE GRCh38 cCREs
print("\n=== 3. ENCODE GRCh38 CARDIAC REGULATORY cCREs (+/- gene window) ===")
enc_sum = {}
for g in ["myh7", "mybpc3", "scn5a"]:
    with open(f"/tmp/enc_{g}_ccres.json") as f:
        d = json.load(f)
    rows = d["data"]["getcCREZScoresQuery"]
    cls = {}
    hi_ac = 0
    hi_ctcf = 0
    for r in rows:
        cg = r.get("ccre_group", "?")
        cls[cg] = cls.get(cg, 0) + 1
        if (r.get("h3k27ac_max_zscore") or 0) >= 3.0:
            hi_ac += 1
        if (r.get("ctcf_max_zscore") or 0) >= 3.0:
            hi_ctcf += 1
    enc_sum[g.upper()] = {"total_ccres": len(rows), "h3k27ac_z3": hi_ac, "ctcf_z3": hi_ctcf, "classes": cls}
    print(f"  {g.upper():7s}: total={len(rows):3d} | active H3K27ac(Z>=3)={hi_ac:3d} | CTCF(Z>=3)={hi_ctcf:3d} | {cls}")

# 4. Europe PMC curated twin & bursting & penetrance papers
print("\n=== 4. EUROPE PMC CURATED DISCORDANT TWIN & BURSTING EVIDENCE ===")
lit_out = {}
for fn in ["epmc_twin_titles.json", "epmc_bursting.json", "epmc_hcm_penetrance.json"]:
    with open(f"{D3}/{fn}") as f:
        d = json.load(f)
    hits = []
    print(f"\n  --- {fn} (total hits={d.get('hitCount')}) ---")
    for r in d.get("results", [])[:12]:
        item = {
            "year": r.get("pubYear"),
            "cited": r.get("citedByCount", 0),
            "pmid": r.get("pmid"),
            "pmcid": r.get("pmcid"),
            "journal": r.get("journalTitle"),
            "title": r.get("title"),
            "url": f"https://europepmc.org/article/MED/{r.get('pmid')}" if r.get("pmid") else f"https://europepmc.org/article/PMC/{r.get('pmcid')}",
        }
        hits.append(item)
        print(f"    [{item['year']}] (cit={item['cited']:3d}) {item['pmcid'] or item['pmid']} | {item['title'][:105]}")
    lit_out[fn] = {"hitCount": d.get("hitCount"), "top": hits}

# 5. Open Targets GWAS studies
print("\n=== 5. OPEN TARGETS GWAS STUDIES ===")
ot_gwas = {}
for tag in ["hcm", "dcm", "brs", "lqt"]:
    with open(f"{D3}/ot_{tag}_gwas.json") as f:
        d = json.load(f)
    rows = d.get("studies", {}).get("rows", [])
    ot_gwas[tag] = [{"id": r.get("id"), "trait": r.get("traitFromSource"), "nCases": r.get("nCases"), "nControls": r.get("nControls"), "pub": r.get("publicationFirstAuthor"), "year": (r.get("publicationDate") or "")[:4]} for r in rows[:8]]
    print(f"  {tag.upper()}: {len(rows)} GWAS studies -> top: {[(x['id'], x['nCases'], x['pub']) for x in ot_gwas[tag][:4]]}")

with open(f"{R3}/phase3_omics_and_lit_summary.json", "w") as f:
    json.dump({"gtex_tpm": tpm_tbl, "gtex_eqtls": eqtl_sum, "encode_ccres": enc_sum, "ot_gwas": ot_gwas, "literature": lit_out}, f, indent=2)
print("\nSaved results/phase3/phase3_omics_and_lit_summary.json")
