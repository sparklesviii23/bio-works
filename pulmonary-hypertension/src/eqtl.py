from regional import *
import pyarrow.parquet as pq, pyarrow as pa
import pandas as pd


def equrl(s, n, subset="all"):
    return f"https://ftp.ebi.ac.uk/pub/databases/spot/eQTL/r8/sumstats/QTS{s:06d}/QTD{n:06d}/QTD{n:06d}.{subset}.parquet"


def footer(url):
    path = C / (url.split("/")[-1] + ".footer")
    if not path.exists():
        _, sz = region(url, 0, 9)
        tail = region(url, sz - 65536, sz - 1)[0]
        n = int.from_bytes(tail[-8:-4], "little")
        if n > 65528:
            tail = region(url, sz - n - 8, sz - 1)[0]
        assert tail[-4:] == b"PAR1"
        path.write_bytes(b"PAR1" + tail[-8 - n :])
    return pq.ParquetFile(io.BytesIO(path.read_bytes()))


if __name__ == "__main__" and sys.argv[1:] == ["test"]:
    pf = footer(equrl(51, 919))
    print(pf.schema.names, pf.num_row_groups, pf.metadata.num_rows)
    for i in [0, pf.num_row_groups // 2, pf.num_row_groups - 1]:
        rg = pf.metadata.row_group(i)
        print(
            i,
            rg.num_rows,
            [
                (
                    pf.schema.names[k],
                    str(c.statistics.min)[:28],
                    str(c.statistics.max)[:28],
                    c.total_compressed_size,
                )
                if c.statistics
                else (pf.schema.names[k], "-")
                for k in range(rg.num_columns)
                for c in [rg.column(k)]
            ][:15],
        )


class Slice(io.RawIOBase):
    def __init__(self, total, start, data):
        self.total, self.start, self.data, self.i = total, start, data, 0

    def tell(self):
        return self.i

    def seekable(self):
        return True

    def readable(self):
        return True

    def seek(self, offset, whence=0):
        self.i = [0, self.i, self.total][whence] + offset
        return self.i

    def read(self, n=-1):
        a = self.i - self.start
        assert a >= 0 and n >= 0 and a + n <= len(self.data), (
            self.i,
            n,
            self.start,
            len(self.data),
        )
        self.i += n
        return self.data[a : a + n]


def extract(study, n):
    url = equrl(study, n)
    path = C / f"QTD{n:06d}_region.parquet"
    if path.exists():
        return path
    pf = footer(url)
    k = pf.schema.names.index("position")
    rr = [pf.metadata.row_group(i) for i in range(pf.num_row_groups)]
    low = pd.Series([rg.column(k).statistics.min for rg in rr])
    hi = pd.Series([rg.column(k).statistics.max for rg in rr])
    # Chromosomes stored in lexicographic order, validated against every decoded row.
    idx = low.index[low.diff() < -1e7].tolist()
    assert len(idx) >= 20, idx
    a, b = idx[2], idx[3]
    target = (
        (low <= 52406908)
        & (hi >= 51406908)
        & (low.index >= a)
        & (low.index < b)
        & ((hi - low) < 10000000)
    )
    groups = low.index[target].tolist()
    assert groups and len(groups) <= 30, groups
    lead = lambda c: min(
        k for k in [c.dictionary_page_offset, c.data_page_offset] if k is not None
    )
    allcols = [
        rg.column(j) for i in groups for rg in [rr[i]] for j in range(rg.num_columns)
    ]
    start = min(map(lead, allcols))
    end = max(lead(c) + c.total_compressed_size for c in allcols) - 1
    print(n, groups, start, end, end - start, flush=True)
    data, total = region(url, start, end)
    src = Slice(total, start, data)
    pp = pq.ParquetFile(src, metadata=pf.metadata)
    d = pp.read_row_groups(groups, use_threads=False).to_pandas()
    assert d.chromosome.astype(str).eq("12").all(), d.chromosome.value_counts()
    assert d.position.min() <= 51406908 and d.position.max() >= 52406908, (
        d.position.min(),
        d.position.max(),
    )
    d = d.loc[d.position.between(51406908, 52406908)]
    d.to_parquet(path, compression="zstd", index=False)
    record(
        path,
        url,
        "chr12:51406908-52406908 GRCh38; validated row group chromosome, min and max",
    )
    print(
        n,
        len(d),
        d.gene_id.nunique(),
        int((d.gene_id == "ENSG00000139567").sum()),
        flush=True,
    )
    return path


if __name__ == "__main__" and sys.argv[1:] != ["test"]:
    for n in sys.argv[1:]:
        s, n = map(int, n.split("-"))
        extract(s, n)
