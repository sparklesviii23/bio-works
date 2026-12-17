"""Public phase 3 reference. Use the tabix linear index to retrieve a small interval.
Do not export IDs, single-person records or genotypes with the analysis release.
"""

from regional import *

base = "https://ftp.1000genomes.ebi.ac.uk/vol1/ftp/release/20130502/"
pattern = "ALL.chr{chromosome}.phase3_shapeit2_mvncall_integrated_v5b.20130502.genotypes.vcf.gz"
panel = "integrated_call_samples_v3.20130502.ALL.panel"


def acquire(chromosome=12,lo=51800000,hi=53100000):
    name=pattern.format(chromosome=chromosome)
    p = C / f"ref{chromosome}.interval.gz"
    h = C / f"ref{chromosome}.header.gz"
    g = C / "ref12.panel"
    t = C / (name + ".tbi")
    for f, link in [(t, name + ".tbi"), (g, panel)]:
        if not f.exists():
            f.write_bytes(region(base + link, 0, 2000000)[0])
        record(f, base + link, "Phase 3 public reference, 20130502")
    if not h.exists():
        h.write_bytes(region(base + name, 0, 131071)[0])
    record(h, base + name, "header from first 131072 bytes")
    with gzip.open(t, "rb") as index:

        def word():
            return int.from_bytes(index.read(4), "little")

        assert index.read(4) == b"TBI\x01" and word() == 1
        fields = [word() for _ in range(7)]
        assert index.read(fields[-1]).strip(b"\x00") == str(chromosome).encode()
        for i in range(word()):
            word()
            index.read(16 * word())
        n = word()
        starts = [int.from_bytes(index.read(8), "little") >> 16 for i in range(n)]
    left = starts[(lo >> 14) - 1]
    right = starts[(hi >> 14) + 10] + 65536
    assert 0 < right - left < 50000000
    if not p.exists() or p.stat().st_size != right - left + 1:
        p.write_bytes(region(base + name, left, right)[0])
    assert p.stat().st_size == right - left + 1
    record(
        p,
        base + name,
        f"BGZF bytes {left}-{right}, full region across {lo} to {hi}",
    )
    return h, g, p


def parse(chromosome=12,lo=51800000,hi=53100000):
    import numpy as np, pandas as pd

    h, g, p = acquire(chromosome,lo,hi)
    ids = (
        next(
            l
            for l in b"".join(blocks(h.read_bytes())).splitlines()
            if l.startswith(b"#CHROM")
        )
        .decode()
        .split("\t")[9:]
    )
    reference = pd.read_table(g, usecols=["sample", "pop", "super_pop"]).set_index(
        "sample"
    )
    assert set(ids) == set(reference.index) and len(ids) == len(reference) == 2504
    reference = reference.loc[ids].reset_index(drop=True)
    records = []
    rows = []
    data = b"".join(blocks(p.read_bytes())).splitlines()[1:-1]
    assert (
        int(data[0].split(b"\t", 2)[1]) < lo
        and int(data[-1].split(b"\t", 2)[1]) > hi
    )
    for line in data:
        chrom, pos, rs, ref, alt, qual, passed, info, fmt, gt = line.split(b"\t", 9)
        assert chrom == str(chromosome).encode()
        pos = int(pos)
        if pos < lo or pos > hi:
            continue
        if not (
            len(ref) == len(alt) == 1
            and passed == b"PASS"
            and ref in b"ACGT"
            and alt in b"ACGT"
        ):
            continue
        assert fmt == b"GT"
        a = np.frombuffer(gt + b"\t", dtype=np.uint8).reshape((len(ids), 4))
        assert np.all(a[:, 1] == 124) and np.all(a[:, 3] == 9)
        l = a[:, 0] - 48
        r = a[:, 2] - 48
        assert not np.any((l > 1) | (r > 1))
        rows.append(l + r)
        records.append((pos, rs.decode(), ref.decode(), alt.decode()))
    d = pd.DataFrame(records, columns=["pos37", "rs", "ref", "alt"])
    assert (
        d.pos37.is_monotonic_increasing
        and not d.duplicated(["pos37", "ref", "alt"]).any()
    )
    return d, np.stack(rows), reference


if __name__ == "__main__":
    print([x.name for x in acquire()])
