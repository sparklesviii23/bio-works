"""Generate a dated snapshot or inspect a fresh ClinicalTrials.gov query without overwriting it."""

import argparse
import csv
import json
import subprocess
from pathlib import Path
from urllib.parse import urlencode

HERE = Path(__file__).resolve().parent
QUERY = "(lecanemab OR BAN2401 OR donanemab OR LY3002813 OR aducanumab OR gantenerumab OR trontinemab OR remternetug OR solanezumab) AND (tau OR etalanetug OR E2814 OR AADvac1 OR diranersen OR bepranemab OR BIIB080 OR posdinemab OR semorinemab OR gosuranemab OR zagotenemab OR tilavonemab OR ACI-35 OR JNJ-2056 OR ACI-7104)"
URL = "https://clinicaltrials.gov/api/v2/studies?" + urlencode(
    {
        "query.intr": QUERY,
        "pageSize": 1000,
        "countTotal": "true",
        "fields": "NCTId,BriefTitle,InterventionName,InterventionOtherName,OverallStatus,HasResults",
    }
)
if __name__ == "__main__":
    cmd = argparse.ArgumentParser(description=__doc__)
    cmd.add_argument(
        "--freeze",
        action="store_true",
        help="Save only if there is no previous snapshot",
    )
    freeze = cmd.parse_args().freeze
    results = json.loads(subprocess.check_output(["curl", "-fsSL", URL]))
    assert len(results["studies"]) == results["totalCount"]
    rows = []
    for record in results["studies"]:
        page = record["protocolSection"]
        n = page["identificationModule"]["nctId"]
        rows.append(
            {
                "id": n,
                "title": page["identificationModule"]["briefTitle"],
                "status": page["statusModule"]["overallStatus"],
                "interventions": " | ".join(
                    x["name"] for x in page["armsInterventionsModule"]["interventions"]
                ),
                "posted_results": record["hasResults"],
            }
        )
        print(n, rows[-1]["posted_results"], rows[-1]["interventions"])
    if freeze:
        with (HERE / "registry.csv").open("x", newline="") as out:
            w = csv.DictWriter(out, fieldnames=list(rows[0]), lineterminator="\n")
            w.writeheader()
            w.writerows(rows)
