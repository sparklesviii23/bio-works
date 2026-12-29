"""ANO3 human genetic and functional evidence. Preserve alternate transcript numbering."""

import csv, gzip, hashlib, json, re
from collections import defaultdict, Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent
D, O = ROOT / "data", ROOT / "results"
GEN = "[OBSERVED HUMAN GENETICS]"
BOUND = "[INFERRED PHYSICAL BOUND]"
PRE = "[OBSERVED ELECTROPHYSIOLOGY/PRECLINICAL]"
TISSUE = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
AA = dict(
    zip(
        "Ala Cys Asp Glu Phe Gly His Ile Lys Leu Met Asn Pro Gln Arg Ser Thr Val Trp Tyr Ter".split(),
        "ACDEFGHIKLMNPQRSTVWY*",
    )
)
POSITIVE = {"Pathogenic", "Likely pathogenic", "Pathogenic/Likely pathogenic"}


def read(name):
    with (D / name).open() as fp:
        return list(csv.DictReader(fp))


def write(name, rows):
    with (O / (name + ".csv")).open("w", newline="") as fp:
        out = csv.DictWriter(fp, list(rows[0]))
        out.writeheader()
        out.writerows(rows)


def accession():
    return json.loads((D / "Q9BYT9.json").read_text())


def clinvar():
    ids = json.loads((D / "clinvar_ids.json").read_text())["esearchresult"]
    assert len(set(ids["idlist"])) == len(ids["idlist"]) == int(ids["count"])
    records = {}
    for path in sorted(D.glob("clinvar_*.json.gz")):
        block = json.loads(gzip.decompress(path.read_bytes()))["result"]
        for i in block["uids"]:
            assert i not in records
            records[i] = block[i]
    assert set(records) == set(ids["idlist"])
    return [records[i] for i in ids["idlist"]]


def parse(r, seq):
    title = r["title"]
    result = "other locus or region"
    if "(ANO3)" in title:
        result = "noncoding or unspecified"
        m = re.search(r"\(p\.([A-Z][a-z]+)(\d+)(.*?)\)", title)
        if m:
            ref = AA[m[1]]
            pos = int(m[2])
            alt = AA.get(
                m[3], {"fs": "fs", "del": "-", "_Phe475insSerValPhe": "insSVF", "=": "="}.get(m[3])
            )
            if not alt:
                raise ValueError(title)
            if ref == "*":
                result = "stop lost"
            elif alt == "=":
                result = "synonymous"
            elif title.startswith("NM_001313726.2") and pos <= 76:
                result = "alternative N terminus"
            else:
                if title.startswith("NM_001313726.2"):
                    pos -= 61
                else:
                    assert title.startswith("NM_031418.4")
                assert seq[pos - 1] == ref, title
                return ref + str(pos) + alt, "mapped"
    return "", result


def ps():
    rows = []
    for r in read("ps_pixels.csv"):
        c = (611 - float(r["basal_y"])) * 30 / 222
        e = (953 - float(r["control_y"])) * 80 / 222
        f = (953 - float(r["siANO6_y"])) * 80 / 222
        rows.append(
            dict(
                key=r["key"],
                basal=round(c, 4),
                control=round(e, 4),
                siANO6=round(f, 4),
                si_delta_pp=round(f - e, 4),
                basal_graphical_pp=round(2 * 30 / 222, 4),
                stim_graphical_pp=round(2 * 80 / 222, 4),
                evidence=PRE,
            )
        )
    write("ps", rows)


def physiological_checks():
    from scipy.stats import rankdata
    import itertools, numpy as np

    y = {r["key"]: r for r in csv.DictReader((O / "ps.csv").read_text().splitlines())}
    panel = []
    for r in read("physiology_pixels.csv"):
        k = r["key"]
        panel.append(
            dict(
                key=k,
                basal_ps=float(y[k]["basal"]),
                siANO6_ps=float(y[k]["siANO6"]),
                ER_release_nM=round((646 - float(r["ER_y"])) * 600 / 147, 3),
                SOCE_nM=round((646 - float(r["SOCE_y"])) * 600 / 147, 3),
                PI_au=round((395.28 - float(r["PI_y"])) * 10 / (395.28 - 131.64), 4),
                ORAI1_axis=round((439 - float(r["ORAI1_y"])) * 0.5 / 150, 4)
                if r["ORAI1_y"]
                else None,
                evidence=PRE,
            )
        )
    write("paired_assays", panel)
    pairs = []
    for feature in ["ER_release_nM", "SOCE_nM", "PI_au", "ORAI1_axis"]:
        for response in ["basal_ps", "siANO6_ps"]:
            x = [r[feature] for r in panel[2:]]
            ry = rankdata([r[response] for r in panel[2:]])
            perms = [np.corrcoef(ry, xx)[0, 1] for xx in itertools.permutations(rankdata(x))]
            pairs.append(
                dict(
                    feature=feature,
                    response=response,
                    n=4,
                    rho=round(perms[0], 6),
                    permutation_p=round(sum(abs(v) >= abs(perms[0]) - 1e-8 for v in perms) / 24, 6),
                    evidence=BOUND,
                )
            )
    write("paired_ranks", pairs)
    currents = []
    for r in read("currents_pixels.csv"):
        scale = float(r["units_per_span"]) / (float(r["axis0"]) - float(r["axis1"]))
        val = lambda key: round((float(r["axis0"]) - float(r[key])) * scale, 3)
        currents.append(
            {
                **{k: r[k] for k in ["figure", "channel", "v", "stim", "n", "units"]},
                "rest": val("rest_y"),
                "stimulated": val("stim_y"),
                "reading_2px": round(2 * scale, 3),
                "warning": r["warning"],
                "evidence": PRE,
            }
        )
    write("currents", currents)
    v = currents[-1]
    four = sum((665 - p) * 600 / 135 for p in (565, 594, 616, 624))
    write(
        "summary_check",
        [
            dict(
                figure="4C",
                key="S651N",
                n=9,
                bar=v["stimulated"],
                lower_if_others_nonnegative_2px=round((four - 4 * 2 * 600 / 135) / 9, 3),
                evidence=BOUND,
            )
        ],
    )


def validate():
    for item in read("manifest.csv"):
        if hashlib.sha256((D / item["file"]).read_bytes()).hexdigest() != item["sha256"]:
            raise ValueError("snapshot checksum mismatch " + item["file"])
    assert {r["pmid"] for r in read("pmid_scan.csv")} == set(
        json.loads((D / "pmids.json").read_text())["esearchresult"]["idlist"]
    )


def main():
    validate()
    O.mkdir(exist_ok=True)
    ps()
    physiological_checks()
    u = accession()
    seq = u["sequence"]["value"]
    variants = defaultdict(list)
    raw = []
    for r in clinvar():
        key, status = parse(r, seq)
        gc = r["germline_classification"]
        grade = gc["description"]
        raw.append(
            dict(
                vcv=r["accession_version"],
                title=r["title"],
                key=key,
                map=status,
                grade=grade,
                review=gc["review_status"],
                consequence="|".join(r["molecular_consequence_list"]),
                trait="|".join(i["trait_name"] for i in gc["trait_set"]),
                evidence=GEN,
            )
        )
        if key:
            variants[key].append(("ClinVar", grade, r["accession_version"]))
    write("clinvar", raw)
    for i in u["features"]:
        if i["type"] == "Natural variant":
            alt = i["alternativeSequence"]
            key = (
                alt["originalSequence"]
                + str(i["location"]["start"]["value"])
                + alt["alternativeSequences"][0]
            )
            variants[key].append(
                ("UniProt", "DYT24" if "DYT24" in i["description"] else "Natural", i["featureId"])
            )
    if (D / "published.csv").exists():
        for r in read("published.csv"):
            if r["key"]:
                variants[r["key"]].append(("Literature", r["type"], r["pmid"]))
    rows = []
    for key, vals in variants.items():
        ref, p, alt = re.fullmatch(r"([A-Z])(\d+)(.+)", key).groups()
        assert seq[int(p) - 1] == ref, key
        joined = lambda n: "|".join(sorted(set(x[n] for x in vals)))
        rows.append(
            dict(
                key=key,
                position=int(p),
                ref=ref,
                alt=alt,
                source=joined(0),
                evidence=GEN,
                change={
                    "-": "deletion",
                    "*": "stop",
                    "fs": "frameshift",
                    "insSVF": "insertion",
                    "insN": "insertion",
                }.get(alt, "missense"),
                clinical="|".join(sorted(set(g for s, g, i in vals if s == "ClinVar"))),
                P_LP=int(any(s == "ClinVar" and g in POSITIVE for s, g, i in vals)),
                reported=int(any(s == "Literature" or g == "DYT24" for s, g, i in vals)),
                description=joined(1),
                ids=joined(2),
            )
        )
    rows.sort(key=lambda r: (r["position"], r["alt"]))
    write("catalog", rows)
    print("ANO3", len(rows), sum(r["P_LP"] for r in rows), Counter(r["map"] for r in raw))


if __name__ == "__main__":
    main()
