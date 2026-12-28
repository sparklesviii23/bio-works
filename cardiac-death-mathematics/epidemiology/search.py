"""Optional live metadata refresh. Outputs to stdout, never changes locked inputs."""

import datetime
import json
import subprocess
import urllib.parse


def get(url, **params):
    if params:
        url += "?" + urllib.parse.urlencode(params)
    try:
        data = json.loads(
            subprocess.check_output(
                ["curl", "-fsSL", "--retry", "2", "--max-time", "40", url]
            )
        )
        return data
    except (ValueError, subprocess.CalledProcessError) as e:
        print(str(e), file=__import__("sys").stderr)
        return {}


def main():
    report = {
        "utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "searches": [],
        "crossref": [],
    }
    seeds = "EXT_ID:(16545646 OR 41313719 OR 39378245 OR 12831814)"
    queries = [
        seeds,
        '(TITLE_ABS:"PROFID" AND TITLE_ABS:"sudden cardiac death" AND FIRST_PDATE:[2024-10-01 TO 2026-12-27])',
        '(TITLE_ABS:"Fingesture" AND TITLE_ABS:"ejection fraction")',
        '(TITLE_ABS:"Oregon" AND TITLE_ABS:"sudden" AND TITLE_ABS:"ejection fraction" AND TITLE_ABS:"population")',
        '(TITLE_ABS:"sudden cardiac death" AND TITLE_ABS:"prediction" AND TITLE_ABS:"ejection fraction" AND TITLE_ABS:"external validation" AND FIRST_PDATE:[2024-01-01 TO 2026-12-27])',
        '(TITLE_ABS:"sudden cardiac death" AND TITLE_ABS:"prediction" AND TITLE_ABS:"ARIC" AND TITLE_ABS:"CHS")',
        '(TITLE_ABS:"sudden" AND TITLE_ABS:"POST SCD" AND TITLE_ABS:"autopsy" AND TITLE_ABS:"arrhythmic")',
        '(TITLE:("correction" OR "retraction" OR "erratum" OR "withdrawal" OR "corrigendum") AND (TITLE:"Fingesture" OR TITLE:"Oregon Sudden Unexpected Death Study" OR TITLE:"Maastricht Circulatory Arrest Registry" OR TITLE:"individual participant data from pooled cohorts" OR TITLE:"Left ventricular ejection fraction and myocardial fibrosis in sudden cardiac death"))',
    ]
    for q in queries:
        query = "SRC:MED AND " + q
        r = get(
            "https://www.ebi.ac.uk/europepmc/webservices/rest/search",
            query=query,
            format="json",
            pageSize=100,
            resultType="core",
        )
        rows = [
            {
                k: x[k]
                for k in (
                    "id",
                    "title",
                    "doi",
                    "pmcid",
                    "hasSuppl",
                    "pubYear",
                    "commentCorrectionList",
                    "pubTypeList",
                )
                if k in x
            }
            for x in r.get("resultList", {}).get("result", [])
        ]
        report["searches"].append(
            dict(query=query, hits=r.get("hitCount"), retrieved=len(rows), records=rows)
        )
    for seed in report["searches"][0]["records"]:
        doi = seed["doi"]
        r = get("https://api.crossref.org/works/" + doi).get("message", {})
        report["crossref"].append(
            {
                k: r.get(k)
                for k in ("DOI", "title", "update-to", "updated-by", "relation")
            }
        )
    for nct in ["NCT00000609", "NCT05665608"]:
        d = get("https://clinicaltrials.gov/api/v2/studies/" + nct).get(
            "protocolSection", {}
        )
        report[nct] = {
            "title": d.get("identificationModule", {}).get("briefTitle"),
            "status": d.get("statusModule", {}).get("overallStatus"),
            "primary": d.get("outcomesModule", {}).get("primaryOutcomes"),
        }
    print(json.dumps(report, indent=2, ensure_ascii=False))
    if len(report["crossref"]) != 4 or any(
        x["hits"] is None for x in report["searches"]
    ):
        raise SystemExit("Incomplete live response, check stderr.")


if __name__ == "__main__":
    main()
