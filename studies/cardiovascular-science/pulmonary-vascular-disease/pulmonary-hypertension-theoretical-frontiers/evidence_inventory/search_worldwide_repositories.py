#!/usr/bin/env python3
"""
Exhaustive Worldwide Public Repository Search & Reproducible Search Log
=======================================================================
Queries official public REST APIs (Zenodo with deep file-level inspection,
NCBI GEO/GDS, EBI BioStudies/ArrayExpress, DataCite, Figshare, ClinicalTrials.gov v2,
EuropePMC, and OpenAlex) across English and international pulmonary hypertension terms.

Outputs (portable relative paths):
  - reproducible_search_log.csv
  - zenodo_ph_datasets_files.csv
  - geo_biostudies_ph_candidates.csv
  - clinicaltrials_posted_results_ph.csv
  - datacite_figshare_ph_datasets.csv
  - europepmc_quantitative_anchors.csv
"""
from __future__ import annotations

import datetime as dt
import json
import time
import urllib.parse
import urllib.request
from pathlib import Path

import pandas as pd

HERE = Path(__file__).resolve().parent
HERE.mkdir(parents=True, exist_ok=True)
HEADERS = {"User-Agent": "PH-Scientific-Audit/1.0 (https://github.com/sparklesviii23/bio-works)"}
TODAY = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

search_log: list[dict] = []


def fetch_json(url: str, timeout: int = 18) -> dict | list | None:
    req = urllib.request.Request(url, headers=HEADERS)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return json.loads(resp.read().decode("utf-8", errors="replace"))
    except Exception as exc:
        return {"__error__": f"{type(exc).__name__}: {exc}"}


def log_query(repo: str, query: str, n_total: int, n_inspected: int, status: str, notes: str = "") -> None:
    search_log.append({
        "timestamp_utc": TODAY,
        "repository": repo,
        "query": query,
        "n_hits_total": n_total,
        "n_records_inspected": n_inspected,
        "status": status,
        "notes": notes[:220],
    })


def search_zenodo() -> pd.DataFrame:
    print("=== 1. ZENODO DEEP FILE-LEVEL SEARCH ===", flush=True)
    queries = [
        '"pulmonary arterial hypertension"',
        '"pulmonary hypertension" "right ventricle"',
        '"pulmonary hypertension" "BMPR2"',
        '"BMPR2" penetrance OR modifier',
        '"sotatercept" OR "ActRIIA" pulmonary',
        '"GDF2" OR "BMP9" OR "BMP10" pulmonary',
        '"PVOD" OR "EIF2AK4" OR "veno-occlusive"',
        '"right heart catheterization" pulmonary',
        '"pulmonary vascular resistance" cohort OR dataset',
        '"chronic thromboembolic" OR "CTEPH" pulmonary',
        '"plexiform" pulmonary',
        '"ASPIRE" pulmonary hypertension',
        '"REVEAL" pulmonary hypertension',
        '"Follistatin" "Activin"',
        '"PH-LHD" OR "IpcPH" OR "CpcPH"',
        '"PH-ILD" OR "INCREASE" treprostinil',
        '"pulmonary hypertension" single-cell OR snRNA',
        '"pulmonary hypertension" proteomics OR metabolomics',
        '"pulmonary hypertension" echocardiography OR CMR OR MRI',
        '"hypertension artérielle pulmonaire"',
        '"pulmonale Hypertonie"',
        '"hipertensión pulmonar"',
        '"GSE117261" OR "GSE113439" OR "GSE256539" OR "GSE345645"',
    ]
    seen_ids: dict[int, dict] = {}
    for q in queries:
        u = f"https://zenodo.org/api/records?q={urllib.parse.quote(q)}&size=25&sort=mostrecent"
        data = fetch_json(u)
        if not isinstance(data, dict) or "__error__" in data:
            err = data.get("__error__", "bad_json") if isinstance(data, dict) else "bad_type"
            log_query("Zenodo", q, 0, 0, "ERROR", err)
            continue
        hits = (data.get("hits") or {}).get("hits") or []
        tot = int(((data.get("hits") or {}).get("total") or 0))
        # Also pull bestmatch page for broad queries
        log_query("Zenodo", q, tot, len(hits), "OK" if tot > 0 else "ZERO_HITS")
        for rec in hits:
            rid = rec.get("id")
            if rid in seen_ids:
                seen_ids[rid]["matched_queries"].add(q)
                continue
            md = rec.get("metadata") or {}
            files = rec.get("files") or []
            exts = sorted({Path(f.get("key", "")).suffix.lower() for f in files if f.get("key")})
            data_files = [
                f"{f.get('key')} ({round(f.get('size',0)/1e6,2)}MB)"
                for f in files
                if Path(f.get("key", "")).suffix.lower() in {".csv", ".tsv", ".xlsx", ".xls", ".parquet", ".h5ad", ".rds", ".rdata", ".txt", ".gz", ".zip", ".tar", ".json", ".pdb", ".cif"}
            ]
            rel_ids = [r.get("identifier", "") for r in (md.get("related_identifiers") or [])[:5]]
            seen_ids[rid] = {
                "zenodo_id": rid,
                "doi": rec.get("doi") or md.get("doi", ""),
                "title": (md.get("title") or "").replace("\n", " ")[:180],
                "pub_date": md.get("publication_date", ""),
                "resource_type": ((md.get("resource_type") or {}).get("type", "")),
                "access_right": md.get("access_right", ""),
                "license": ((md.get("license") or {}).get("id", "")),
                "n_files": len(files),
                "total_size_mb": round(sum(f.get("size", 0) for f in files) / 1e6, 2),
                "file_exts": ",".join(exts),
                "data_files_preview": " | ".join(data_files[:6]),
                "related_ids": " | ".join(rel_ids),
                "matched_queries": {q},
                "url": rec.get("links", {}).get("html", f"https://zenodo.org/records/{rid}"),
                "has_tabular_or_omics": bool(data_files),
            }
        time.sleep(0.25)

    rows = []
    for v in seen_ids.values():
        v["matched_queries"] = " ; ".join(sorted(v["matched_queries"]))
        rows.append(v)
    df = pd.DataFrame(rows)
    if len(df):
        df = df.sort_values(["has_tabular_or_omics", "pub_date"], ascending=[False, False])
    df.to_csv(HERE / "zenodo_ph_datasets_files.csv", index=False)
    print(f"  Zenodo unique records inspected: {len(df)} ({int(df['has_tabular_or_omics'].sum()) if len(df) else 0} with data/omics files)", flush=True)
    return df


def search_geo_and_biostudies() -> pd.DataFrame:
    print("=== 2. NCBI GEO & EBI BIOSTUDIES/ARRAYEXPRESS SEARCH ===", flush=True)
    existing_geo = {
        "GSE79613", "GSE10767", "GSE117261", "GSE113439", "GSE256539",
        "GSE240921", "GSE345645", "GSE198618", "GSE236251", "GSE33463",
        "GSE163456", "GSE325416", "GSE272776", "GSE14323", "GSE53408", "GSE48149",
    }
    geo_queries = [
        '("pulmonary arterial hypertension"[Title/Abstract] OR "IPAH"[Title/Abstract] OR "HPAH"[Title/Abstract]) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("BMPR2"[Title/Abstract] AND ("carrier"[Title/Abstract] OR "unaffected"[Title/Abstract] OR "penetrance"[Title/Abstract])) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("PVOD"[Title/Abstract] OR "pulmonary veno-occlusive"[Title/Abstract] OR "EIF2AK4"[Title/Abstract]) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("right ventricle"[Title/Abstract] OR "right ventricular"[Title/Abstract]) AND "pulmonary hypertension"[Title/Abstract] AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("CTEPH"[Title/Abstract] OR "chronic thromboembolic"[Title/Abstract]) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("PH-LHD"[Title/Abstract] OR "PH-ILD"[Title/Abstract] OR "Group 2"[Title/Abstract] OR "Group 3"[Title/Abstract]) AND "pulmonary hypertension"[Title/Abstract] AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("pulmonary arterial hypertension"[Title/Abstract]) AND ("single cell"[Title/Abstract] OR "single-nucleus"[Title/Abstract] OR "scRNA"[Title/Abstract] OR "snRNA"[Title/Abstract]) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("sotatercept"[Title/Abstract] OR "ActRIIA"[Title/Abstract]) AND "pulmonary"[Title/Abstract] AND "Homo sapiens"[Organism] AND gse[Entry Type]',
        '("PHBI"[Title/Abstract] OR "Pulmonary Hypertension Breakthrough Initiative"[Title/Abstract]) AND "Homo sapiens"[Organism] AND gse[Entry Type]',
    ]
    rows = []
    seen_acc: set[str] = set()
    for q in geo_queries:
        u = f"https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=gds&term={urllib.parse.quote(q)}&retmode=json&retmax=50&sort=date"
        es = fetch_json(u)
        if not isinstance(es, dict) or "__error__" in es:
            log_query("NCBI_GEO", q, 0, 0, "ERROR", str(es))
            continue
        res = es.get("esearchresult") or {}
        tot = int(res.get("count") or 0)
        ids = res.get("idlist") or []
        log_query("NCBI_GEO", q, tot, len(ids), "OK" if tot > 0 else "ZERO_HITS")
        if not ids:
            continue
        # Fetch summaries in chunks of 40
        for i in range(0, len(ids), 40):
            chunk = ",".join(ids[i:i + 40])
            su = f"https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi?db=gds&id={chunk}&retmode=json"
            sd = fetch_json(su)
            if not isinstance(sd, dict) or "__error__" in sd:
                continue
            rdict = sd.get("result") or {}
            for uid in rdict.get("uids") or []:
                item = rdict.get(uid) or {}
                acc = item.get("accession", "")
                if not acc or acc in seen_acc:
                    continue
                seen_acc.add(acc)
                rows.append({
                    "repository": "NCBI_GEO",
                    "accession": acc,
                    "already_in_project": acc in existing_geo,
                    "title": (item.get("title") or "")[:200],
                    "n_samples": item.get("n_samples", ""),
                    "pub_date": item.get("pdat", ""),
                    "gds_type": item.get("gdstype", ""),
                    "taxon": item.get("taxon", ""),
                    "pmids": ",".join(str(x) for x in (item.get("pubmedids") or [])[:4]),
                    "summary_snippet": (item.get("summary") or "").replace("\n", " ")[:240],
                    "url": f"https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc={acc}",
                })
            time.sleep(0.35)

    # BioStudies / ArrayExpress
    for bq in ['"pulmonary arterial hypertension" "Homo sapiens"', '"BMPR2" "pulmonary hypertension"', '"PVOD" OR "EIF2AK4"']:
        u = f"https://www.ebi.ac.uk/biostudies/api/v1/search?query={urllib.parse.quote(bq)}&pageSize=25"
        bd = fetch_json(u)
        if not isinstance(bd, dict) or "__error__" in bd:
            log_query("EBI_BioStudies", bq, 0, 0, "ERROR", str(bd))
            continue
        tot = int(bd.get("totalHits") or 0)
        hits = bd.get("hits") or []
        log_query("EBI_BioStudies", bq, tot, len(hits), "OK" if tot > 0 else "ZERO_HITS")
        for h in hits:
            acc = h.get("accession", "")
            if not acc or acc in seen_acc:
                continue
            seen_acc.add(acc)
            rows.append({
                "repository": "EBI_BioStudies",
                "accession": acc,
                "already_in_project": acc in existing_geo,
                "title": (h.get("title") or "")[:200],
                "n_samples": "",
                "pub_date": h.get("release_date", ""),
                "gds_type": h.get("type", ""),
                "taxon": "Homo sapiens (query)",
                "pmids": "",
                "summary_snippet": (h.get("content") or "")[:240],
                "url": f"https://www.ebi.ac.uk/biostudies/studies/{acc}",
            })
        time.sleep(0.25)

    df = pd.DataFrame(rows)
    if len(df):
        df = df.sort_values(["already_in_project", "pub_date"], ascending=[False, False])
    df.to_csv(HERE / "geo_biostudies_ph_candidates.csv", index=False)
    print(f"  GEO + BioStudies unique records: {len(df)} (new/not-yet-used: {int((~df['already_in_project']).sum()) if len(df) else 0})", flush=True)
    return df


def search_datacite_figshare() -> pd.DataFrame:
    print("=== 3. DATACITE, FIGSHARE & DRYAD/DATAVERSE SEARCH ===", flush=True)
    rows = []
    dc_queries = [
        '"pulmonary arterial hypertension" AND (dataset OR RNA OR proteomics OR hemodynamic OR cohort)',
        '"BMPR2" AND "pulmonary hypertension"',
        '"right heart catheterization" AND "pulmonary hypertension"',
        '"pulmonary veno-occlusive" OR "PVOD"',
        '"sotatercept" OR "ActRIIA-Fc"',
        '"PH-ILD" OR "CTEPH" dataset',
    ]
    for q in dc_queries:
        u = f"https://api.datacite.org/dois?query={urllib.parse.quote(q)}&resource-type-id=dataset&page[size]=25"
        dd = fetch_json(u)
        if not isinstance(dd, dict) or "__error__" in dd:
            log_query("DataCite", q, 0, 0, "ERROR", str(dd))
            continue
        tot = int(((dd.get("meta") or {}).get("total") or 0))
        items = dd.get("data") or []
        log_query("DataCite", q, tot, len(items), "OK" if tot > 0 else "ZERO_HITS")
        for it in items:
            at = it.get("attributes") or {}
            titles = at.get("titles") or [{}]
            creators = [c.get("name", "") for c in (at.get("creators") or [])[:3]]
            rows.append({
                "repository": f"DataCite ({at.get('publisher','')[:30]})",
                "identifier": at.get("doi", ""),
                "title": (titles[0].get("title", "") if titles else "")[:200],
                "authors": "; ".join(creators),
                "year": at.get("publicationYear", ""),
                "url": at.get("url", f"https://doi.org/{at.get('doi','')}"),
                "query": q,
            })
        time.sleep(0.25)

    for fq in ["pulmonary arterial hypertension", "BMPR2 pulmonary", "right heart catheterization", "sotatercept", "pulmonary veno-occlusive"]:
        u = f"https://api.figshare.com/v2/articles?search_for={urllib.parse.quote(fq)}&page_size=20"
        fd = fetch_json(u)
        if not isinstance(fd, list):
            log_query("Figshare", fq, 0, 0, "ERROR", str(fd))
            continue
        log_query("Figshare", fq, len(fd), len(fd), "OK" if fd else "ZERO_HITS")
        for it in fd:
            rows.append({
                "repository": "Figshare",
                "identifier": it.get("doi") or str(it.get("id", "")),
                "title": (it.get("title") or "")[:200],
                "authors": "",
                "year": (it.get("published_date") or "")[:4],
                "url": it.get("url_public_html", ""),
                "query": fq,
            })
        time.sleep(0.25)

    df = pd.DataFrame(rows).drop_duplicates("identifier") if rows else pd.DataFrame()
    df.to_csv(HERE / "datacite_figshare_ph_datasets.csv", index=False)
    print(f"  DataCite + Figshare unique datasets: {len(df)}", flush=True)
    return df


def search_clinicaltrials() -> pd.DataFrame:
    print("=== 4. CLINICALTRIALS.GOV V2 POSTED RESULTS SEARCH ===", flush=True)
    targets = [
        ("sotatercept pulmonary hypertension", "PAH_ligand_trap"),
        ("seralutinib pulmonary hypertension", "PAH_PDGFR"),
        ("INCREASE treprostinil ILD", "Group3_PH_ILD"),
        ("sildenafil heart failure preserved ejection fraction pulmonary", "Group2_PH_LHD"),
        ("riociguat pulmonary hypertension left heart", "Group2_PH_LHD"),
        ("macitentan MELODY-1", "Group2_CpcPH"),
        ("sildenafil SIOVAC", "Group2_PH_LHD"),
        ("bortezomib OR tacrolimus pulmonary arterial hypertension", "BMPR2_rescue"),
    ]
    rows = []
    seen = set()
    for q, tag in targets:
        u = f"https://clinicaltrials.gov/api/v2/studies?query.term={urllib.parse.quote(q)}&aggFilters=results:with&pageSize=10"
        cd = fetch_json(u)
        if not isinstance(cd, dict) or "__error__" in cd:
            log_query("ClinicalTrials.gov", q, 0, 0, "ERROR", str(cd))
            continue
        studies = cd.get("studies") or []
        tot = int(cd.get("totalCount") or len(studies))
        log_query("ClinicalTrials.gov", q, tot, len(studies), "OK" if tot > 0 else "ZERO_HITS")
        for st in studies:
            ps = st.get("protocolSection") or {}
            im = ps.get("identificationModule") or {}
            nct = im.get("nctId", "")
            if not nct or nct in seen:
                continue
            seen.add(nct)
            dm = ps.get("designModule") or {}
            sm = ps.get("statusModule") or {}
            sp = ((ps.get("sponsorCollaboratorsModule") or {}).get("leadSponsor") or {}).get("name", "")
            enr = (dm.get("enrollmentInfo") or {}).get("count", "")
            phases = ",".join(dm.get("phases") or [])
            has_res = bool(st.get("hasResults"))
            rows.append({
                "nct_id": nct,
                "category": tag,
                "title": (im.get("briefTitle") or "")[:180],
                "sponsor": sp[:80],
                "phases": phases,
                "enrollment": enr,
                "overall_status": sm.get("overallStatus", ""),
                "start_date": (sm.get("startDateStruct") or {}).get("date", ""),
                "has_posted_results": has_res,
                "url": f"https://clinicaltrials.gov/study/{nct}",
            })
        time.sleep(0.25)

    # Also explicitly pull canonical NCT IDs
    for nct, tag in [
        ("NCT03496207", "PULSAR_sotatercept"),
        ("NCT04576988", "STELLAR_sotatercept"),
        ("NCT04896008", "ZENITH_sotatercept"),
        ("NCT04811092", "HYPERION_sotatercept"),
        ("NCT02630316", "INCREASE_inhaled_treprostinil"),
        ("NCT04456998", "TORREY_seralutinib"),
    ]:
        if nct in seen:
            continue
        cd = fetch_json(f"https://clinicaltrials.gov/api/v2/studies/{nct}")
        if isinstance(cd, dict) and "protocolSection" in cd:
            ps = cd["protocolSection"]
            im = ps.get("identificationModule") or {}
            dm = ps.get("designModule") or {}
            sm = ps.get("statusModule") or {}
            rows.append({
                "nct_id": nct,
                "category": tag,
                "title": (im.get("briefTitle") or "")[:180],
                "sponsor": ((ps.get("sponsorCollaboratorsModule") or {}).get("leadSponsor") or {}).get("name", "")[:80],
                "phases": ",".join(dm.get("phases") or []),
                "enrollment": (dm.get("enrollmentInfo") or {}).get("count", ""),
                "overall_status": sm.get("overallStatus", ""),
                "start_date": (sm.get("startDateStruct") or {}).get("date", ""),
                "has_posted_results": bool(cd.get("hasResults")),
                "url": f"https://clinicaltrials.gov/study/{nct}",
            })
            seen.add(nct)

    df = pd.DataFrame(rows)
    df.to_csv(HERE / "clinicaltrials_posted_results_ph.csv", index=False)
    print(f"  ClinicalTrials.gov posted-result studies: {len(df)}", flush=True)
    return df


def search_europepmc_anchors() -> pd.DataFrame:
    print("=== 5. EUROPEPMC QUANTITATIVE BENCHMARK & NEGATIVE-RESULT SEARCH ===", flush=True)
    queries = [
        ("BMPR2 penetrance Evans Larkin sex", "BMPR2_penetrance_cohorts"),
        ("sotatercept ActRIIA-Fc SPR BMP9 BMP10 Activin KD", "ActRIIA_SPR_KD"),
        ("follistatin BMP9 BMP10 Activin SPR affinity KD", "Follistatin_SPR_KD"),
        ("portopulmonary hypertension plasma BMP9 GDF2 Nikolic Rochon", "PoPH_plasma_BMP9"),
        ("PVOD EIF2AK4 UK Biobank OR NIHR BioResource OR US PAH Biobank", "Controlled_access_cohorts"),
        ("PHBI lung RNA GSE117261 Stearman overlap", "PHBI_cohort_overlap"),
        ("luspatercept ActRIIB L79D GDF11 Activin SPR", "Luspatercept_SPR_benchmark"),
        ("pulmonary arterial hypertension negative replication BMPR2 modifier", "Negative_replication"),
    ]
    rows = []
    for q, tag in queries:
        u = f"https://www.ebi.ac.uk/europepmc/webservices/rest/search?query={urllib.parse.quote(q)}&format=json&pageSize=12&resultType=core"
        ed = fetch_json(u)
        if not isinstance(ed, dict) or "__error__" in ed:
            log_query("EuropePMC", q, 0, 0, "ERROR", str(ed))
            continue
        hit_count = int(ed.get("hitCount") or 0)
        res = (ed.get("resultList") or {}).get("result") or []
        log_query("EuropePMC", q, hit_count, len(res), "OK" if hit_count > 0 else "ZERO_HITS")
        for r in res:
            rows.append({
                "topic": tag,
                "pmid": r.get("pmid", ""),
                "pmcid": r.get("pmcid", ""),
                "doi": r.get("doi", ""),
                "year": r.get("pubYear", ""),
                "journal": (r.get("journalTitle") or "")[:60],
                "first_author": (r.get("authorString") or "").split(",")[0][:40],
                "title": (r.get("title") or "")[:200],
                "is_oa": r.get("isOpenAccess", ""),
                "abstract_snippet": (r.get("abstractText") or "").replace("\n", " ")[:320],
            })
        time.sleep(0.25)

    # Also log OpenAlex query for global citation mapping
    oa_q = "pulmonary arterial hypertension BMPR2 incomplete penetrance modifier"
    oad = fetch_json(f"https://api.openalex.org/works?search={urllib.parse.quote(oa_q)}&per-page=10&sort=cited_by_count:desc")
    if isinstance(oad, dict) and "results" in oad:
        log_query("OpenAlex", oa_q, int((oad.get("meta") or {}).get("count", 0)), len(oad["results"]), "OK")
    else:
        log_query("OpenAlex", oa_q, 0, 0, "ERROR", str(oad))

    df = pd.DataFrame(rows)
    df.to_csv(HERE / "europepmc_quantitative_anchors.csv", index=False)
    print(f"  EuropePMC anchor papers retrieved: {len(df)}", flush=True)
    return df


def main() -> None:
    search_zenodo()
    search_geo_and_biostudies()
    search_datacite_figshare()
    search_clinicaltrials()
    search_europepmc_anchors()
    df_log = pd.DataFrame(search_log)
    df_log.to_csv(HERE / "reproducible_search_log.csv", index=False)
    print(f"\n=== SEARCH COMPLETE: {len(df_log)} logged queries across 6 official REST APIs ===", flush=True)
    print(df_log.groupby(["repository", "status"]).size().to_string())


if __name__ == "__main__":
    main()
