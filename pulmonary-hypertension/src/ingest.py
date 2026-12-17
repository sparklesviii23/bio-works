"""Verify the supplied archive and materialize data and source text. Never execute embedded programs."""

import csv, io, sys, zipfile, hashlib, subprocess, shutil
from pathlib import Path

src = Path(
    sys.argv[1] if len(sys.argv) > 1 else "~/Downloads/PH-Complete-Research.zip"
).expanduser()
assert (
    hashlib.file_digest(src.open("rb"), "sha256").hexdigest()
    == "4404804e5a181a0aee2df28f5928b4e34349ffaf63bf69b8488931e4842a9faa"
), "This analysis is locked to the supplied archive."
out = Path("cache/prior")
out.mkdir(exist_ok=True, parents=True)
digest = lambda d: hashlib.sha256(d).hexdigest()
files = []


def write(rel, data):
    name = out / rel
    if not name.resolve().is_relative_to(out.resolve()):
        raise ValueError(rel)
    name.parent.mkdir(parents=True, exist_ok=True)
    name.write_bytes(data)


with zipfile.ZipFile(src) as z:
    sums = {l[66:]: l[:64] for l in z.read("SHA256SUMS.txt").decode().splitlines() if l}
    for path in z.namelist():
        d = z.read(path)
        h = digest(d)
        if path in sums:
            assert h == sums[path]
        files.append((path, "", len(d), h, "verified" if path in sums else "unlisted"))
        if path.endswith(".zip"):
            folder = {
                "PAH-research": "wall1",
                "Wall-2-Observability-Followup": "obs",
                "Wall-2-RV-PA-Research-Package": "wall2",
                "PH-Unified-Frontier": "uni",
                "PH-Phase3-Frontier": "p3",
                "PH-RV-Phase4": "p4",
                "PH-Layer1": "l1",
            }[Path(path).stem]
            with zipfile.ZipFile(io.BytesIO(d)) as j:
                for f in j.infolist():
                    if f.is_dir():
                        continue
                    assert f.file_size < 500_000_000
                    rel = (
                        f.filename
                        if folder == "wall1"
                        else f.filename.partition("/")[2]
                    )
                    body = j.read(f)
                    files.append(
                        (path, f.filename, len(body), digest(body), "CRC checked")
                    )
                    if rel and not rel.endswith((".pdf", ".png", ".pdb", ".sh")):
                        write(Path(folder) / rel, body)
        else:
            write(Path("docs") / Path(path).name, d)
            if path.endswith(".pdf") and shutil.which("pdftotext"):
                p = out / "docs" / Path(path).name
                subprocess.run(
                    ["pdftotext", "-layout", str(p), str(p.with_suffix(".txt"))],
                    check=True,
                )
    assert not set(sums) - set(z.namelist())
with open("results/provenance.csv", "w") as f:
    w = csv.writer(f)
    w.writerow(["member", "nested", "bytes", "sha256", "check"])
    w.writerows(files)
print(
    len(sums),
    "checksums match;",
    len(files) - len(z.namelist()),
    "nested files read; outer hash",
    hashlib.file_digest(src.open("rb"), "sha256").hexdigest(),
)
