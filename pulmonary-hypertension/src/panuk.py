"""Public Pan-UKB outputs, UK Biobank project 31063. See attribution in README and sources.
A small regional extract of tagged inverse-rank-normalized summary results. No individual records.
"""

from regional import *

TRAITS = {
    30030: "Ht",
    30020: "Hb",
    30010: "RBC",
    30040: "MCV",
    30050: "MCH",
    30060: "MCHC",
    30080: "PLT",
    30000: "WBC",
    30600: "Alb",
    30860: "TP",
    30070: "RDW",
    30240: "Retic percent",
    30250: "Retic count",
    30260: "Mean retic volume",
    30270: "Sphered volume",
    30280: "Immature retic fraction",
    30290: "High scatter percent",
    30300: "High scatter count",
}


def offsets(data):
    with gzip.GzipFile(fileobj=io.BytesIO(data)) as f:

        def word():
            return int.from_bytes(f.read(4), "little")

        assert f.read(4) == b"TBI\x01"
        n = word()
        args = [word() for _ in range(7)]
        chrs = f.read(args[-1]).strip(b"\x00").split(b"\x00")
        assert len(chrs) == n
        for chrom in chrs:
            for i in range(word()):
                word()
                f.read(word() * 16)
            m = word()
            delta = struct.unpack("<" + str(m) + "Q", f.read(m * 8))
            if chrom == b"12":
                return [t >> 16 for t in delta]
    raise ValueError("missing chromosome")


def download(k):
    kind = "biomarkers" if k in [30600, 30860] else "continuous"
    u = (
        "https://pan-ukb-us-east-1.s3.amazonaws.com/sumstats_flat_files/"
        + kind
        + "-"
        + str(k)
        + "-both_sexes-irnt.tsv.bgz"
    )
    p = C / f"pan{k}_interval.tsv.gz"
    comment = (
        "chr12:51800000-53100000 hg19, Tabix linear offset, CRC on complete blocks"
    )
    if not p.exists():
        t = C / f"pan{k}.tbi"
        if not t.exists():
            t.write_bytes(region(u + ".tbi", 0, 3999999)[0])
        record(t, u + ".tbi", "Tabix index")
        i = offsets(t.read_bytes())
        lo = 51800000
        hi = 53100000
        assert i[lo >> 14] < i[hi >> 14]
        hdr = next(blocks(region(u, 0, 131071)[0])).splitlines()[0]
        assert hdr.startswith(b"chr\tpos\tref\talt\t")
        r, _ = region(u, i[(lo >> 14) - 2], i[(hi >> 14) + 4] + 131071)
        raw = b"".join(blocks(r)).splitlines()[1:-1]
        pos = lambda s: int(s.split(b"\t", 2)[1])
        assert pos(raw[0]) < lo and pos(raw[-1]) > hi
        filtered = [s for s in raw if s.startswith(b"12\t") and lo <= pos(s) <= hi]
        assert all(pos(r) <= pos(s) for r, s in zip(filtered, filtered[1:]))
        content = b"\n".join([hdr] + filtered) + b"\n"
        p.write_bytes(gzip.compress(content, mtime=0))
    record(p, u, comment)
    return p


def run():
    from concurrent.futures import ThreadPoolExecutor, as_completed

    with ThreadPoolExecutor(2) as pool:
        jobs = {pool.submit(download, k): k for k in TRAITS}
        for j in as_completed(jobs):
            try:
                print(jobs[j], j.result(), flush=True)
            except Exception as e:
                print(jobs[j], repr(e), flush=True)
    for j in jobs:
        j.result()


if __name__ == "__main__":
    run()
