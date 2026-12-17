from geo import grab
from pathlib import Path
import tarfile, shutil, hashlib


def bioc(pkg, ver, section="data/annotation"):
    base = "https://bioconductor.posit.co/packages/3.21/" + section + "/src/contrib/"
    index = grab(
        base + "PACKAGES", section.replace("/", "_") + "_packages.txt"
    ).read_text()
    row = index.split("Package: " + pkg + "\nVersion: " + ver + "\n")[-1].split("\n\n")[
        0
    ]
    assert "MD5sum: " in row
    f = grab(base + pkg + "_" + ver + ".tar.gz")
    assert (
        hashlib.file_digest(f.open("rb"), "md5").hexdigest()
        == row.split("MD5sum: ")[1].split("\n")[0]
    ), f
    return f


def db(pkg, ver):
    p = Path("cache") / (pkg + ".sqlite")
    if not p.exists():
        with tarfile.open(bioc(pkg, ver)) as tf:
            names = [n for n in tf.getnames() if n.endswith(".sqlite")]
            assert len(names) == 1
            with tf.extractfile(names[0]) as source, p.open("wb") as dest:
                shutil.copyfileobj(source, dest)
    return p


if __name__ == "__main__":
    print(bioc("GeomxTools", "3.12.1", "bioc"), flush=True)
    for n, v in [
        ("hugene20sttranscriptcluster.db", "8.8.0"),
        ("org.Rn.eg.db", "3.21.0"),
        ("org.Hs.eg.db", "3.21.0"),
    ]:
        print(db(n, v), flush=True)
