"""Refresh the exact PDBs, sequence records and public AlphaFold v6 tar members."""

from pathlib import Path
import csv, gzip, hashlib, subprocess

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
MANIFEST = ROOT / "sources.csv"
TAR = "https://ftp.ebi.ac.uk/pub/databases/alphafold/latest/UP000005640_9606_HUMAN_v6.tar"


def sha(blob):
    return hashlib.sha256(blob).hexdigest()


def download(row):
    args = ["curl", "-fsSL", "--retry", "4", "--retry-all-errors"]
    if row["offset"]:
        start = int(row["offset"])
        args += ["-r", f"{start}-{start + int(row['bytes']) - 1}", "--max-filesize", "3000000"]
    return subprocess.check_output(args + [row["url"]])


def verify(refresh=False):
    for row in csv.DictReader(MANIFEST.open()):
        f = DATA / row["file"]
        blob = download(row) if refresh else f.read_bytes()
        assert len(blob) == int(row["bytes"]) and sha(blob) == row["sha256"], row["file"]
        if row["coordinate_sha256"]:
            coord = gzip.decompress(blob) if f.suffix == ".gz" else blob
            assert sha(coord) == row["coordinate_sha256"]
        if refresh:
            f.write_bytes(blob)


if __name__ == "__main__":
    verify(True)
