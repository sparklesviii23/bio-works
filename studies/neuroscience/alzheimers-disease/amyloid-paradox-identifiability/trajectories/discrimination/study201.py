"""Reproduce the six-arm adjusted changes from the Study 201 registry and Table S4."""

import argparse
import csv
import hashlib
import io
import json
import math
from pathlib import Path
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "private" / "disc_201.json"
TABLE = HERE / "study201.csv"
NCT = "NCT01767311"
URL = f"https://clinicaltrials.gov/api/v2/studies/{NCT}"
COLUMNS = (
    "arm",
    "dose_mgkg",
    "interval_days",
    "month",
    "outcome",
    "mean",
    "se",
    "n",
    "unit",
)
ARMS = {
    "Placebo": ("placebo", 0, 0),
    "Lecanemab 2.5 mg/kg Biweekly": ("2.5q2", 2.5, 14),
    "Lecanemab 5 mg/kg Monthly": ("5q4", 5, 28),
    "Lecanemab 5 mg/kg Biweekly": ("5q2", 5, 14),
    "Lecanemab 10 mg/kg Monthly": ("10q4", 10, 28),
    "Lecanemab 10 mg/kg Biweekly": ("10q2", 10, 14),
}
# Swanson et al. (2021), supplement, Table S4. Individual arms only.
# Registry outcome 1 has a mean and SD, not this adjusted estimate and SE.
ADCOMS_12 = (
    ("0.131", "0.013", 187),
    ("0.158", "0.027", 38),
    ("0.149", "0.027", 42),
    ("0.139", "0.021", 67),
    ("0.102", "0.014", 165),
    ("0.085", "0.017", 93),
)
# Independent cross-check against the same publication, Table S7.
CDRSB_18 = (
    ("1.499", "0.160", 161),
    ("1.227", "0.338", 34),
    ("1.713", "0.334", 36),
    ("1.463", "0.250", 67),
    ("1.248", "0.169", 149),
    ("1.102", "0.213", 84),
)
# Registry outcome numbers start at 1. Each tuple specifies a title fragment,
# source unit, and sub-measure suffix mapped to output name and visit totals.
SCORE = "score on a scale"
MRI = "cubic millimeters"
CSF = "picogram per milliliter (pg/mL)"
UNITS = {SCORE: "points", MRI: "mm3", CSF: "pg/mL", "centiloids": "CL"}
OUTCOMES = {
    3: ("Amyloid Positron", "centiloids", {"": ("pet", (306, 277))}),
    4: ("ADCOMS at Month 18", SCORE, {"": ("adcoms", (514,))}),
    5: ("(CDR-SB)", SCORE, {"": ("cdrsb", (598, 531))}),
    6: ("(ADAS-Cog)", SCORE, {"": ("adas", (592, 511))}),
    7: (
        "Cerebrospinal Fluid",
        CSF,
        {
            " in CSF Amyloid-beta (1-42)": ("csf_ab42", (87, 70)),
            " in CSF t-tau": ("csf_ttau", (62, 52)),
            " in CSF p -tau": ("csf_ptau", (87, 71)),
        },
    ),
    8: ("Total Hippocampal", MRI, {"": ("hippocampus", (630, 568, 506))}),
    9: (
        "Left and Right Hippocampal",
        MRI,
        {
            " in Left Hippocampus Volume": ("hippocampus_left", (630, 568, 506)),
            " in Right Hippocampus Volume": ("hippocampus_right", (630, 568, 506)),
        },
    ),
    10: ("Whole Brain", MRI, {"": ("brain", (625, 561, 503))}),
    11: ("Total Ventricular", MRI, {"": ("ventricles", (631, 567, 505))}),
}


def require(condition, context):
    if not condition:
        raise ValueError(f"Unexpected Study 201 data for {context}")


def by_group(entries, ids):
    indexed = {e["groupId"]: e for e in entries}
    require(len(entries) == 6 and indexed.keys() == ids, "arm identifiers")
    return indexed


def extract(record):
    require(
        record["protocolSection"]["identificationModule"]["nctId"] == NCT, "trial ID"
    )
    measures = record["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    eligible = {
        i
        for i, o in enumerate(measures, 1)
        if o["title"].startswith("Core Study Phase:")
        and o["paramType"] == "LEAST_SQUARES_MEAN"
    }
    require(eligible == OUTCOMES.keys(), "core outcome set")
    for number, (fragment, unit, endpoints) in OUTCOMES.items():
        outcome = measures[number - 1]
        require(
            fragment in outcome["title"]
            and outcome["unitOfMeasure"] == unit
            and outcome["dispersionType"] == "Standard Error",
            outcome["title"],
        )
        # The PET table shortens the prefix in one arm.
        groups = {g["title"].split(": ", 1)[1]: g["id"] for g in outcome["groups"]}
        ids = set(groups.values())
        require(groups.keys() == ARMS.keys() and len(ids) == 6, "treatment schedules")
        classes = {c.get("title", ""): c for c in outcome["classes"]}
        require(
            len(classes)
            == len(outcome["classes"])
            == sum(len(v) for _, v in endpoints.values()),
            outcome["title"],
        )
        if number == 4:
            for regimen, estimate in zip(ARMS.values(), ADCOMS_12, strict=True):
                yield (*regimen, 12, "adcoms", *estimate, UNITS[unit])
        for suffix, (key, totals) in endpoints.items():
            months = (6, 12, 18)[-len(totals) :]
            for month, total in zip(months, totals):
                # Month 18 ADCOMS is the only single-visit table.
                visit = classes[
                    "" if number == 4 else f"Change at Month {month}{suffix}"
                ]
                (denom,) = outcome["denoms"] if number == 4 else visit["denoms"]
                counts = by_group(denom["counts"], ids)
                require(
                    denom["units"] == "Participants"
                    and sum(int(c["value"]) for c in counts.values()) == total,
                    (key, month, "n"),
                )
                (category,) = visit["categories"]
                measurements = by_group(category["measurements"], ids)
                for label, regimen in ARMS.items():
                    gid = groups[label]
                    n = int(counts[gid]["value"])
                    mean, se = measurements[gid]["value"], measurements[gid]["spread"]
                    require(
                        n > 0
                        and math.isfinite(float(mean))
                        and 0 < float(se) < math.inf,
                        (label, key, month),
                    )
                    yield (*regimen, month, key, mean, se, n, UNITS[unit])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="Compare against study201.csv without rewriting it",
    )
    args = parser.parse_args()
    raw = SOURCE.read_bytes() if SOURCE.exists() else urlopen(URL, timeout=30).read()
    rows = list(extract(json.loads(raw)))
    require(
        len(rows) == len({(r[0], r[3], r[4]) for r in rows}) == 174,
        "unique output rows",
    )
    require(
        tuple(r[5:8] for r in rows if r[3:5] == (18, "cdrsb")) == CDRSB_18, "Table S7"
    )
    buffer = io.StringIO()
    writer = csv.writer(buffer, lineterminator="\n")
    writer.writerow(COLUMNS)
    writer.writerows(rows)
    data = buffer.getvalue().encode()
    if args.check:
        require(TABLE.read_bytes() == data, "CSV comparison")
    else:
        TABLE.write_bytes(data)
    if not SOURCE.exists():
        SOURCE.parent.mkdir(parents=True, exist_ok=True)
        SOURCE.write_bytes(raw)
    print(f"{NCT} · {len(rows)} rows · CSV SHA-256 {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
