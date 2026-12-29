"""Fetch the experimental structures using the public wwPDB mirror."""

from pathlib import Path
import gzip, json, csv, hashlib, subprocess, urllib.parse
from concurrent.futures import ThreadPoolExecutor

DATA = Path(__file__).resolve().parent / "data"
OBS = "[OBSERVED 3D STRUCTURE]"
ACCESSIONS = "5UD7 5UD8 5ELI 6Y6C 6B8O 1NFN 1GS9 2L7B 7Q4B 7Q4M 4XXD 3BAE 5MYX 8OLN".split()
URL = "https://files.rcsb.org/download/{}.pdb.gz"


def sha(blob):
    return hashlib.sha256(blob).hexdigest()


def get(code):
    path = DATA / (code + ".pdb.gz")
    if not path.exists():
        blob = subprocess.check_output(["curl", "-fsSL", "--retry", "3", URL.format(code)])
        if not gzip.decompress(blob).startswith(b"HEADER"):
            raise ValueError(code)
        path.write_bytes(blob)
    raw = path.read_bytes()
    lines = gzip.decompress(raw).decode("ascii").splitlines()

    def field(key, i):
        return " ".join(x[i:].strip() for x in lines if x.startswith(key))

    chainmap = " ".join(
        k[2] + "=" + k[6]
        for k in (x.split() for x in lines if x.startswith("DBREF "))
        if k[5] == "UNP"
    )
    if not chainmap:
        chainmap = {
            "3BAE": "A=P05067_fragment_sequence",
            "5MYX": "E=P05067_pE3_sequence F=P05067_pE3_sequence",
        }[code]
    return dict(
        pdb=code,
        title=field("TITLE ", 10),
        method=field("EXPDTA ", 10),
        resolution=field("REMARK   2 RESOLUTION.", 22),
        atom_chains="".join(sorted(set(x[21] for x in lines if x.startswith("ATOM ")))),
        uniprot=chainmap,
        bytes=len(raw),
        sha256_gzip=sha(raw),
        sha256_pdb=sha(gzip.decompress(raw)),
        url=URL.format(code),
        evidence=OBS,
    )


def query(term):
    req = {
        "query": {"type": "terminal", "service": "full_text", "parameters": {"value": term}},
        "return_type": "entry",
    }
    url = "https://search.rcsb.org/rcsbsearch/v2/query?json=" + urllib.parse.quote(
        json.dumps(req, separators=(",", ":"))
    )
    resp = subprocess.check_output(
        ["curl", "-fsSL", "--retry", "2", "-w", "\n%{http_code}", url], text=True
    )
    raw, status = resp.rsplit("\n", 1)
    if status not in ("200", "204"):
        raise ValueError(status)
    data = json.loads(raw) if status == "200" else {}
    return dict(
        term=term,
        status=status,
        n=data.get("total_count", 0),
        ids=" ".join(x["identifier"] for x in data.get("result_set", [])),
        url=url,
        evidence=OBS,
    )


def save(file, rows):
    with (DATA / file).open("w", newline="") as f:
        out = csv.DictWriter(f, rows[0].keys())
        out.writeheader()
        out.writerows(rows)


if __name__ == "__main__":
    DATA.mkdir(exist_ok=True)
    with ThreadPoolExecutor(4) as pool:
        save("manifest.csv", list(pool.map(get, ACCESSIONS)))
        save(
            "pdb_terms.csv",
            list(pool.map(query, ["lecanemab", "donanemab", "BAN2401", "mab158", "LY3002813"])),
        )
