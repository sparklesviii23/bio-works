#!/usr/bin/env python3
"""Pull Open Targets fine-mapped GWAS credible sets & L2G causal modifier genes for HCM, DCM, Brugada, LQT."""
import json
import subprocess

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
D3 = f"{PROJ}/data/phase3"
R3 = f"{PROJ}/results/phase3"
OT = os.environ.get("EXTERNAL_CLI_PATH", "")

with open(f"{D3}/ot_hcm_gwas.json") as f:
    hcm_gwas = json.load(f).get("studies", {}).get("rows", [])

print("ALL HCM GWAS studies in Open Targets:")
for s in hcm_gwas:
    print(" ", s.get("id"), "|", s.get("publicationFirstAuthor"), "|", s.get("traitFromSource"))

studies = {
    "brs_barc2022": "GCST90086158",
    "dcm_tadros2021": "GCST011202",
    "dcm_tadros2021_mtag": "GCST011210",
    "lqt_lahrouchi2020": "GCST010651",
    "hcm_finngen": "FINNGEN_R12_I9_CARDMYOHYP",
}
for s in hcm_gwas:
    auth = (s.get("publicationFirstAuthor") or "").lower()
    if any(k in auth for k in ["harper", "tadros", "jurgens", "pirruccello"]):
        studies["hcm_" + auth.split()[0] + "_" + s["id"][-4:]] = s["id"]

all_loci = {}
for label, sid in studies.items():
    out_p = f"{D3}/ot_cs_{label}.json"
    subprocess.run(["uv", "run", OT, "--output", out_p, "--limit", "60", "get-study-credible-sets", sid], check=True)
    with open(out_p) as f:
        d = json.load(f)
    rows = d.get("credibleSets", {}).get("rows", [])
    loci = []
    print(f"\n=== {label} ({sid}): {len(rows)} fine-mapped credible sets ===")
    for r in rows:
        v = r.get("variant") or {}
        l2g_rows = r.get("l2GPredictions", {}).get("rows", [])
        top_g = [(x["target"]["approvedSymbol"], round(x["score"], 3)) for x in l2g_rows[:3]]
        loci.append({
            "variant_id": v.get("id"),
            "rsId": (v.get("rsIds") or [None])[0] if isinstance(v.get("rsIds"), list) else None,
            "p_exp": r.get("pValueExponent"),
            "beta": r.get("beta"),
            "top_l2g": top_g,
        })
    for x in loci[:18]:
        print("  %-24s | p=1e%-4s | L2G=%s" % (x["variant_id"], x["p_exp"], x["top_l2g"]))
    all_loci[label] = {"study_id": sid, "n_credible_sets": len(rows), "loci": loci}

with open(f"{R3}/ot_gwas_modifier_loci.json", "w") as f:
    json.dump(all_loci, f, indent=2)
print("\nSaved results/phase3/ot_gwas_modifier_loci.json")
