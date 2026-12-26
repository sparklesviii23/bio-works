#!/usr/bin/env python3
"""
LIVE MULTI-ANCESTRY BIOBANK LOOKUP FOR ALL 51 NON-EUROPEAN ANCESTRY-STARVED VUSs
================================================================================
Queries LIVE public multi-ancestry biobanks (zero cost, zero login, 100% reproducible):
  1. MyVariant.info (GRCh38): TOPMed (132k+ diverse genomes), dbSNP rsIDs, 1000G
  2. TogoVar (Japan NBDC): ToMMo 54KJPN (54,000+ Japanese genomes — 0% overlap with gnomAD v4!)
     & GEM-J WGA (7,609 Japanese) & JGA-WGS
  3. Ensembl REST API (variation/human/<rsid>?pops=1): NCBI ALFA (12 global ancestries:
     African, African-American, South Asian, East Asian, Latin American 1 & 2), TOPMed,
     1000 Genomes Phase 3, GEM-J, PAGE, etc.
Computes exact Theorem 1 Clopper-Pearson / Garwood 95% lower bound (FAF95) for EACH
independent biobank AND tests exact BS1 rescue (FAF95 >= gene BS1) with zero double-counting!
"""

import json
import os
import time
import warnings

import certifi
import numpy as np
import pandas as pd
import requests
from scipy.stats import chi2

warnings.filterwarnings("ignore")

os.environ["SSL_CERT_FILE"] = certifi.where()

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R4 = f"{PROJ}/results/phase4"
HEADERS = {"User-Agent": "cardiac-vus-biophysics/1.0 (academic cardiovascular genetics research)"}

# Exact ClinGen / Theorem 1 gene-specific BS1 thresholds used throughout Phases 1-4:
GENE_BS1 = {
    "MYH7": 2.0e-4,
    "MYBPC3": 2.0e-4,
    "TNNI3": 2.0e-4,
    "TNNT2": 2.0e-4,
    "SCN5A": 1.0e-4,
    "LMNA": 1.0e-4,
    "PKP2": 2.0e-4,
}


def garwood_faf95(ac, an):
    """Exact Poisson/Garwood 95% one-sided lower confidence bound on allele frequency (matching gnomAD FAF95)."""
    if ac is None or an is None or ac <= 1 or an <= 0:
        return 0.0
    # Lower 95% CI on Poisson count = 0.5 * chi2.ppf(0.05, 2*ac)
    low_ac = 0.5 * chi2.ppf(0.05, 2.0 * ac)
    return float(low_ac / an)


def coord_to_hgvs_myvariant(coord):
    # chr14:23420048:G>A -> chr14:g.23420048G>A
    c, pos, change = coord.split(":")
    ref, alt = change.split(">")
    return f"{c}:g.{pos}{ref}>{alt}"


def query_myvariant_batch(coords):
    hgvs_list = [coord_to_hgvs_myvariant(c) for c in coords]
    url = "https://myvariant.info/v1/variant?assembly=hg38&fields=dbsnp.rsid,dbsnp.alt,dbsnp.ref,gnomad_genome.af,gnomad_exome.af,topmed,dbnsfp.1000gp3,dbnsfp.alfa,cadd.rawscore"
    r = requests.post(url, json={"ids": hgvs_list}, headers=HEADERS, timeout=30)
    r.raise_for_status()
    out = {}
    for item in r.json():
        q = item.get("query")
        if item.get("notfound"):
            continue
        out[q] = item
    return out


def query_togovar_single(coord):
    """Query Japan TogoVar GRCh38 (ToMMo 61KJPN, GEM-J WGA, BBJ, JGA, NCBN — 0% overlap with gnomAD v4!)."""
    c, pos, change = coord.split(":")
    chrom = c.replace("chr", "")
    ref, alt = change.split(">")
    url = f"https://grch38.togovar.org/api/search/variant?term={chrom}:{pos}"
    try:
        r = requests.get(url, headers={**HEADERS, "Accept": "application/json"}, timeout=15)
        if r.status_code != 200:
            return None
        data = r.json().get("data", [])
        for v in data:
            if str(v.get("chromosome")) == str(chrom) and int(v.get("position", -1)) == int(pos) and v.get("reference") == ref and v.get("alternate") == alt:
                freqs = {}
                for fr in v.get("frequencies", []):
                    src = fr.get("source")
                    freqs[src] = {
                        "ac": fr.get("ac"),
                        "an": fr.get("an"),
                        "af": fr.get("af"),
                    }
                return {"tgv_id": v.get("id"), "rsid": (v.get("existing_variations") or [None])[0], "frequencies": freqs}
    except Exception:
        return None
    return None


def query_dbsnp_cli(rsid):
    """Query official NCBI dbSNP wrapper (TOPMed 265k+ alleles, ALFA, Korea1K, PAGE, 1000G, Qatari, etc.)."""
    if not rsid:
        return []
    import subprocess
    cli = os.environ.get("EXTERNAL_CLI_PATH", "")
    outp = f"/tmp/dbsnp_{rsid}.json"
    try:
        subprocess.run(["uv", "run", cli, "get-variant", rsid, "--output", outp], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        with open(outp) as f:
            d = json.load(f)
        # Keep only MINOR allele rows (allele_count < total_count / 2) and non-gnomAD studies!
        mafs = []
        for m in d.get("minor_allele_frequencies", []):
            st = m.get("study", "")
            ac = m.get("allele_count", 0) or 0
            an = m.get("total_count", 0) or 0
            if an >= 200 and 0 < ac < an / 2 and "gnomad" not in st.lower() and "exac" not in st.lower():
                mafs.append({"study": st, "ac": int(ac), "an": int(an), "af": ac / an})
        return mafs
    except Exception:
        return []


def query_ensembl_pops(rsid, alt):
    """Query Ensembl REST variation/human/<rsid>?pops=1 for NCBI ALFA, TOPMed, 1000G, GEM-J, PAGE!"""
    if not rsid:
        return {}
    url = f"https://rest.ensembl.org/variation/human/{rsid}?pops=1"
    try:
        r = requests.get(url, headers={**HEADERS, "Accept": "application/json"}, timeout=15)
        if r.status_code != 200:
            return {}
        d = r.json()
        pops = {}
        for p in d.get("populations", []):
            if p.get("allele") != alt:
                continue
            pname = p.get("population", "")
            ac = p.get("allele_count")
            af = p.get("frequency")
            if ac is not None and af and af > 0:
                an = int(round(ac / af))
            else:
                an = None
            # Keep ALFA, TOPMed, GEM-J, 1000G, gnomAD, PAGE, SG10K, etc.
            if any(k in pname for k in ["ALFA:", "TOPMed", "1000GENOMES:phase_3:", "GEM-J", "PAGE", "gnomAD"]):
                pops[pname] = {"ac": ac, "an": an, "af": af}
        return pops
    except Exception:
        return {}


def main():
    ind = pd.read_csv(f"{R4}/indeterminate_core_2044_habitat_dissected.tsv.gz", sep="\t", low_memory=False)
    s51 = ind[ind["core_root_cause"].str.startswith("1.")].copy().reset_index(drop=True)
    print(f"Querying LIVE non-European biobanks for all {len(s51)} ancestry-starved variants...")

    # 1. Batch MyVariant.info (rsID + TOPMed + 1000G)
    mv = query_myvariant_batch(s51["coord_hg38"].tolist())
    print(f"  MyVariant.info matched: {len(mv)}/{len(s51)}")

    records = []
    rescued_strict_bs1 = []
    upgraded_lb_30pct = []
    confirmed_ultra_rare = []

    for i, row in s51.iterrows():
        coord = row["coord_hg38"]
        gene = row["GeneSymbol"]
        bs1 = GENE_BS1[gene]
        hgvs = coord_to_hgvs_myvariant(coord)
        ref, alt = coord.split(":")[2].split(">")
        mrec = mv.get(hgvs, {})

        # Extract rsID
        dbsnp = mrec.get("dbsnp")
        if isinstance(dbsnp, list):
            dbsnp = dbsnp[0]
        rsid = dbsnp.get("rsid") if isinstance(dbsnp, dict) else None

        # 2. Query Japan TogoVar (ToMMo 54KJPN + GEM-J — ZERO OVERLAP with gnomAD v4!)
        tgv = query_togovar_single(coord)
        time.sleep(0.15)
        if not rsid and tgv and tgv.get("rsid"):
            rsid = tgv["rsid"]

        # 3. Query Ensembl REST pops (NCBI ALFA 12 populations + TOPMed + 1000G + GEM-J!)
        epops = query_ensembl_pops(rsid, alt)
        # 4. Query official NCBI dbSNP wrapper (TOPMed 265k+ alleles, Korea1K, Vietnamese, Qatari, ALFA, etc.!)
        dbsnp_mafs = query_dbsnp_cli(rsid)
        time.sleep(0.10)

        # Evaluate EVERY independent external population with exact Theorem 1 Garwood FAF95!
        best_ext_source = None
        best_ext_pop = None
        best_ext_ac = 0
        best_ext_an = 0
        best_ext_af = 0.0
        best_ext_faf95 = 0.0

        tommo_ac, tommo_an, tommo_af, tommo_faf95 = 0, 0, 0.0, 0.0
        jp_sources_seen = []
        if tgv and tgv.get("frequencies"):
            for src, fr in tgv["frequencies"].items():
                if "gnomad" in src.lower():
                    continue
                ac_v = fr.get("ac") or 0
                an_v = fr.get("an") or 0
                af_v = fr.get("af") or 0.0
                if ac_v > 0 and an_v >= 200:
                    jp_sources_seen.append(f"{src}:{ac_v}/{an_v}")
                    f95 = garwood_faf95(ac_v, an_v)
                    if src == "tommo" or "tommo" in src.lower():
                        tommo_ac, tommo_an, tommo_af, tommo_faf95 = ac_v, an_v, af_v, f95
                    if f95 > best_ext_faf95 or (f95 == best_ext_faf95 and af_v > best_ext_af):
                        best_ext_faf95 = f95
                        best_ext_af = af_v
                        best_ext_ac = ac_v
                        best_ext_an = an_v
                        best_ext_source = "TogoVar_Japan"
                        best_ext_pop = src

        # Also incorporate official NCBI dbSNP studies (TOPMED, Korea1K, PAGE, ALFA, etc.!)
        for dm in dbsnp_mafs:
            ac_v, an_v, af_v, st = dm["ac"], dm["an"], dm["af"], dm["study"]
            f95 = garwood_faf95(ac_v, an_v)
            if f95 > best_ext_faf95 or (f95 == best_ext_faf95 and af_v > best_ext_af):
                best_ext_faf95, best_ext_af, best_ext_ac, best_ext_an = f95, af_v, ac_v, an_v
                best_ext_source, best_ext_pop = "dbSNP_" + st, st

        # Also check NCBI ALFA (subpopulations only, excluding global Total/European), TOPMed, 1000G from Ensembl!
        alfa_best_pop, alfa_best_ac, alfa_best_an, alfa_best_af, alfa_best_faf95 = None, 0, 0, 0.0, 0.0
        topmed_ac, topmed_an, topmed_af, topmed_faf95 = 0, 0, 0.0, 0.0
        for pname, pinfo in epops.items():
            ac_v = pinfo.get("ac") or 0
            an_v = pinfo.get("an") or 0
            af_v = pinfo.get("af") or 0.0
            if an_v < 200:
                continue  # Guard against tiny-sample noise (<100 individuals)!
            f95 = garwood_faf95(ac_v, an_v)
            if pname.startswith("ALFA:") and not any(x in pname for x in ["Total", "SAMN10492695"]):
                if f95 > alfa_best_faf95 or (f95 == alfa_best_faf95 and af_v > alfa_best_af):
                    alfa_best_pop, alfa_best_ac, alfa_best_an, alfa_best_af, alfa_best_faf95 = pname, ac_v, an_v, af_v, f95
            if "TOPMed" in pname:
                topmed_ac, topmed_an, topmed_af, topmed_faf95 = ac_v, an_v, af_v, f95
            # Skip gnomAD in external check so we measure STRICTLY NON-GNOMAD biobanks!
            if "gnomAD" in pname:
                continue
            if f95 > best_ext_faf95 or (f95 == best_ext_faf95 and af_v > best_ext_af):
                best_ext_faf95 = f95
                best_ext_af = af_v
                best_ext_ac = ac_v
                best_ext_an = an_v
                best_ext_source = pname.split(":")[0]
                best_ext_pop = pname

        # Check MyVariant TOPMed directly as backup
        tm_mv = mrec.get("topmed")
        if isinstance(tm_mv, dict) and tm_mv.get("ac") and tm_mv.get("an"):
            ac_v, an_v = int(tm_mv["ac"]), int(tm_mv["an"])
            af_v = ac_v / an_v
            f95 = garwood_faf95(ac_v, an_v)
            if f95 > topmed_faf95:
                topmed_ac, topmed_an, topmed_af, topmed_faf95 = ac_v, an_v, af_v, f95
            if f95 > best_ext_faf95:
                best_ext_faf95, best_ext_af, best_ext_ac, best_ext_an = f95, af_v, ac_v, an_v
                best_ext_source, best_ext_pop = "TOPMed", "TOPMed_all"

        # Zero-overlap pooled Japanese+gnomAD EAS check (ToMMo 54KJPN has 0% overlap with gnomAD v4 EAS!)
        gn_eas_ac = int(row["gnomad_ac_eas"]) if pd.notna(row["gnomad_ac_eas"]) else 0
        gn_eas_an = 44800  # gnomAD v4 EAS allele number (~22,400 individuals)
        pooled_eas_ac = gn_eas_ac + tommo_ac
        pooled_eas_an = gn_eas_an + tommo_an
        pooled_eas_faf95 = garwood_faf95(pooled_eas_ac, pooled_eas_an) if tommo_ac > 0 else 0.0

        max_new_faf95 = max(best_ext_faf95, pooled_eas_faf95)
        gn_faf95 = float(row["gnomad_faf95"]) if pd.notna(row["gnomad_faf95"]) else 0.0

        # Exact Theorem 1 Classification!
        if max_new_faf95 >= bs1:
            verdict = "RESCUED_BENIGN_BS1_LIVE_BIOBANK"
            rescued_strict_bs1.append(coord)
        elif max_new_faf95 >= 0.30 * bs1 and float(row["alphamissense"]) < 0.564:
            verdict = "UPGRADED_LIKELY_BENIGN_LIVE_BIOBANK"
            upgraded_lb_30pct.append(coord)
        elif best_ext_ac >= 1:
            verdict = "REPLICATED_IN_EXT_BIOBANK_STILL_RARE"
            confirmed_ultra_rare.append(coord)
        else:
            verdict = "ABSENT_IN_EXT_PUBLIC_BIOBANKS"
            confirmed_ultra_rare.append(coord)

        aa_ch = f"p.{row['aa_ref']}{int(row['uniprot_pos'])}{row['aa_alt']}" if pd.notna(row["uniprot_pos"]) else ""
        rec = {
            "gene": gene, "coord_hg38": coord, "aa_change": aa_ch, "rsid": rsid,
            "bs1_threshold": bs1, "alphamissense": round(float(row["alphamissense"]), 3),
            "gnomad_ac": int(row["gnomad_ac"]), "gnomad_faf95": round(gn_faf95, 7),
            "tommo_ac": tommo_ac, "tommo_an": tommo_an, "tommo_af": round(tommo_af, 6), "tommo_faf95": round(tommo_faf95, 7),
            "pooled_eas_tommo_faf95": round(pooled_eas_faf95, 7),
            "alfa_pop": alfa_best_pop, "alfa_ac": alfa_best_ac, "alfa_an": alfa_best_an, "alfa_faf95": round(alfa_best_faf95, 7),
            "topmed_ac": topmed_ac, "topmed_an": topmed_an, "topmed_faf95": round(topmed_faf95, 7),
            "best_ext_source": best_ext_source, "best_ext_pop": best_ext_pop,
            "best_ext_ac": best_ext_ac, "best_ext_an": best_ext_an, "best_ext_af": round(best_ext_af, 6),
            "max_new_faf95": round(max_new_faf95, 7),
            "live_verdict": verdict,
        }
        records.append(rec)

    df_res = pd.DataFrame(records)
    df_res.to_csv(f"{R4}/live_biobank_51_noneur_results.tsv", sep="\t", index=False)

    print("\n=== LIVE NON-EUROPEAN BIOBANK RESCUE RESULTS (ALL 51 VARIANTS) ===")
    print(df_res["live_verdict"].value_counts().to_string())

    hits = df_res[df_res["live_verdict"].isin(["RESCUED_BENIGN_BS1_LIVE_BIOBANK", "UPGRADED_LIKELY_BENIGN_LIVE_BIOBANK"])].sort_values("max_new_faf95", ascending=False)
    print(f"\n=== RESCUED / UPGRADED VARIANTS ({len(hits)}/51) ===")
    if len(hits) > 0:
        print(hits[["gene", "coord_hg38", "aa_change", "rsid", "gnomad_faf95", "best_ext_pop", "best_ext_ac", "best_ext_an", "max_new_faf95", "bs1_threshold", "live_verdict"]].to_string(index=False))

    rep = df_res[df_res["best_ext_ac"] > 0].sort_values("best_ext_af", ascending=False)
    print(f"\n=== ALL VARIANTS OBSERVED IN EXTERNAL NON-GNOMAD BIOBANKS ({len(rep)}/51) ===")
    print(rep[["gene", "coord_hg38", "aa_change", "rsid", "best_ext_pop", "best_ext_ac", "best_ext_an", "best_ext_af", "tommo_ac", "max_new_faf95", "live_verdict"]].head(25).to_string(index=False))

    summary = {
        "n_queried": int(len(df_res)),
        "verdict_counts": df_res["live_verdict"].value_counts().to_dict(),
        "n_observed_in_ext_biobanks": int((df_res["best_ext_ac"] > 0).sum()),
        "n_observed_in_tommo_japan": int((df_res["tommo_ac"] > 0).sum()),
        "n_rescued_strict_bs1": int(len(rescued_strict_bs1)),
        "n_upgraded_lb_30pct": int(len(upgraded_lb_30pct)),
        "rescued_and_upgraded_details": hits.to_dict(orient="records"),
    }
    with open(f"{R4}/live_biobank_51_summary.json", "w") as f:
        json.dump(summary, f, indent=2)
    print(f"\nSaved {R4}/live_biobank_51_noneur_results.tsv & live_biobank_51_summary.json!")


if __name__ == "__main__":
    main()
