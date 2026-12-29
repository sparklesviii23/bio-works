"""Public coordinate files, sequences and source tables. Optional checksum-verified refresh."""

import hashlib, csv, subprocess, gzip
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"


def verify(refresh=False):
    for line in csv.DictReader((ROOT / "sources.csv").open()):
        p = DATA / line["file"]
        if refresh and line["mode"] != "transcribed":
            args = ["curl", "-fsSL", "--retry", "4", "--retry-all-errors"]
            if line["offset"]:
                k = int(line["offset"])
                args += ["-r", f"{k}-{k + int(line['bytes']) - 1}", "--max-filesize", "3000000"]
            blob = subprocess.check_output(args + [line["url"]])
        else:
            blob = p.read_bytes()
        assert (
            len(blob) == int(line["bytes"]) and hashlib.sha256(blob).hexdigest() == line["sha256"]
        ), p.name
        if line["coordinate_sha256"]:
            raw = gzip.decompress(blob) if p.suffix == ".gz" else blob
            assert hashlib.sha256(raw).hexdigest() == line["coordinate_sha256"]
        if refresh:
            p.write_bytes(blob)


if __name__ == "__main__":
    verify(True)
