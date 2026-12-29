"""Repackage the fixed-input analysis and verify each archive member."""

from pathlib import Path
import hashlib
import zipfile
from verify_inputs import verify

ROOT = Path(__file__).resolve().parent


def bundle():
    verify()
    files = [
        p
        for p in ROOT.iterdir()
        if p.suffix in {".py", ".template", ".html", ".js", ".sh", ".md", ".txt", ".sha256"}
    ]
    for folder in (
        "genetics",
        "energy",
        "pauses",
        "bridge",
        "circuits",
        "vascular",
        "dynamics",
        "results",
        "figures",
    ):
        files.extend(
            p
            for p in (ROOT / folder).rglob("*")
            if p.is_file()
            and not any(s.startswith(".") or s == "__pycache__" for s in p.relative_to(ROOT).parts)
        )
    sums = ROOT / "SHA256SUMS"
    sums.write_text(
        "".join(
            f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(ROOT)}\n"
            for p in sorted(files)
        )
    )
    archive = ROOT / "gap_workarounds.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for p in sorted(files + [sums]):
            z.write(p, Path(ROOT.name) / p.relative_to(ROOT))
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        for line in sums.read_text().splitlines():
            digest, f = line.split("  ", 1)
            assert hashlib.sha256(z.read(ROOT.name + "/" + f)).hexdigest() == digest
    print(len(files), "analysis files plus checksums")


if __name__ == "__main__":
    bundle()
