"""Public record acquisition via NCBI and UniProt. Reuses local input snapshots."""

from pathlib import Path
import json, gzip, subprocess, time

D = Path(__file__).resolve().parent / "data"


def http(url):
    return subprocess.check_output(["curl", "-fsSL", "--retry", "4", url])


def acquire():
    if not (D / "Q9BYT9.json").exists():
        (D / "Q9BYT9.json").write_bytes(http("https://rest.uniprot.org/uniprotkb/Q9BYT9.json"))
    q = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/"
    if not (D / "clinvar_ids.json").exists():
        (D / "clinvar_ids.json").write_bytes(
            http(q + "esearch.fcgi?db=clinvar&term=ANO3%5Bgene%5D&retmode=json&retmax=10000")
        )
    ids = json.loads((D / "clinvar_ids.json").read_bytes())["esearchresult"]["idlist"]
    for start in range(0, len(ids), 100):
        p = D / f"clinvar_{start:04d}.json.gz"
        if p.exists():
            continue
        time.sleep(0.45)
        raw = http(
            q + "esummary.fcgi?db=clinvar&retmode=json&id=" + ",".join(ids[start : start + 100])
        )
        a = json.loads(raw)
        assert set(a["result"]["uids"]) == set(ids[start : start + 100])
        p.write_bytes(gzip.compress(raw, mtime=0))


def literature():
    import urllib.parse

    q = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/"
    term = "(ANO3[Title/Abstract] OR TMEM16C[Title/Abstract] OR DYT24[Title/Abstract])"
    if not (D / "pmids.json").exists():
        (D / "pmids.json").write_bytes(
            http(
                q
                + "esearch.fcgi?db=pubmed&term="
                + urllib.parse.quote(term)
                + "&retmode=json&retmax=10000"
            )
        )
    ids = json.loads((D / "pmids.json").read_text())["esearchresult"]["idlist"]
    for start in range(0, len(ids), 80):
        p = D.parent / f".tmp/pubmed_{start:04d}.xml"
        if p.exists():
            continue
        time.sleep(0.5)
        raw = http(q + "efetch.fcgi?db=pubmed&retmode=xml&id=" + ",".join(ids[start : start + 80]))
        p.write_bytes(raw)


def scan():
    import xml.etree.ElementTree as ET, re, csv

    rows = []
    for file in sorted((D.parent / ".tmp").glob("pubmed_*.xml")):
        for a in ET.parse(file).getroot():
            title = " ".join("".join(a.find(".//ArticleTitle").itertext()).split())
            pmid = a.findtext(".//PMID")
            abstract = " ".join(" ".join(t.itertext()) for t in a.findall(".//AbstractText"))
            pmc = a.findtext('.//ArticleId[@IdType="pmc"]', "")
            doi = a.findtext('.//ArticleId[@IdType="doi"]', "")
            var = re.findall(
                r"(?<![A-Za-z])(?:[A-Z][a-z]{2}|[A-Z])\d+(?:[A-Z][a-z]{2}|[A-Z]|\*|del)(?![A-Za-z])",
                title + " " + abstract,
            )
            rows.append(
                dict(
                    pmid=pmid,
                    pmc=pmc,
                    doi=doi,
                    variant_tokens=" ".join(var),
                    record=a.tag,
                    evidence="[INFERRED PHYSICAL BOUND]",
                )
            )
    with (D / "pmid_scan.csv").open("w", newline="") as f:
        out = csv.DictWriter(f, rows[0].keys())
        out.writeheader()
        out.writerows(rows)


if __name__ == "__main__":
    D.mkdir(exist_ok=True)
    (D.parent / ".tmp").mkdir(exist_ok=True)
    acquire()
    literature()
    scan()
