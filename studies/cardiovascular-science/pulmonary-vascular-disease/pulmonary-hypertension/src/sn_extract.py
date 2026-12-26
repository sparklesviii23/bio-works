"""Compress raw public 10x matrices to selected genes and donor summaries. Optionally clean our own downloads."""

from common import *
from rvdata import *
import h5py, sys
from scipy import sparse

genes = list(
    dict.fromkeys(
        sum(PANELS.values(), [])
        + (
            "POSTN COL3A1 FAP ACTA2 CX3CR1 SPP1 VCAN CD68 TREM2 HMOX1 BMPR2 ACVRL1 ENG ID1 ID2 ID3 KLF2 SLC2A1 SLC2A4 TGFB1 BMP9 BMP10 GDF2 INHBA INHBB SMAD1 SMAD2 SMAD3 SMAD5 SMAD9 ACVR2A ACVR2B CD74 FN1 TAGLN CDH2 SERPINE1 VIM THBS1 PFKP HK2 LDHA GLS DNM1L FIS1 MFN2 TFRC FTH1 GPX4 ACSL4 NFE2L2 HIF1A CYP1B1 ESR1 ESR2 AR"
        ).split()
    )
)
from panels import focus

genes = list(dict.fromkeys(genes + focus))
labels = Path("cache/snrna_labels.parquet")
if not labels.exists():
    pd.read_excel(supp(26)).to_parquet(labels)
x = pd.read_parquet(labels)
assert len(x) == 61398 and x.cell_id.is_unique
meta0 = meta(geo(345646))
meta0 = meta0[meta0["qc status"] == "included"]


def extract(f, out):
    pid = int(f.name.split("_")[1])
    df = x.loc[x.patient == pid].copy()
    assert len(df) > 0
    assert (
        df.group.nunique() == 1
        and df.group.iloc[0]
        == meta0.loc[
            meta0.supplementary_file_1.str.endswith(f.name), "treatment"
        ].item()
    )
    with h5py.File(f) as file:
        h = file["matrix"]
        row = (
            pd.Index(h["features"]["name"][:].astype(str))
            .str.replace(r"^CTGF$", "CCN2", regex=True)
            .str.replace(r"^CYR61$", "CCN1", regex=True)
        )
        col = pd.Index(h["barcodes"][:].astype(str))
        assert col.is_unique
        sel = col.get_indexer(df.cell_id.str.split("_").str[-1])
        assert (sel >= 0).mean() > 0.8, (pid, (sel >= 0).sum(), len(df))
        df = df.loc[sel >= 0].copy()
        sel = sel[sel >= 0]
        mat = sparse.csc_matrix(
            (h["data"][:], h["indices"][:], h["indptr"][:]), shape=h["shape"][:]
        )
        keep = mat[:, sel]
        df["library"] = np.asarray(keep.sum(axis=0)).ravel()
        df["features"] = np.diff(keep.indptr)
        df["raw_barcodes"] = len(col)
        assert df.library.min() > 0
        for g in genes:
            if g in row:
                assert sum(row == g) == 1, g
        present = [g for g in genes if g in row]
        assert set(S) <= set(present)
        a = keep[[np.flatnonzero(row == g)[0] for g in present]].T.toarray()
        df = pd.concat([df, pd.DataFrame(a, index=df.index, columns=present)], axis=1)
        print(
            pid,
            len(col),
            len(df),
            len(present),
            len(genes),
            df.library.median(),
            round(df.library.corr(df.nCount_RNA), 3),
            flush=True,
        )
        df.to_parquet(out, index=False, compression="zstd")
        assert pd.read_parquet(out).equals(df.reset_index(drop=True))
        assert np.isfinite(df[S]).all().all()


for url in meta0.supplementary_file_1:
    f = Path("cache/geo") / url.split("/")[-1]
    out = Path("cache") / ("sn_" + f.stem.split("_")[1] + ".parquet")
    if not out.exists() or "LTBP2" not in pd.read_parquet(out).columns:
        if not f.exists() and "--local" in sys.argv:
            continue
        acquired=not f.exists()
        if acquired:
            grab(url.replace("ftp://", "https://"))
        extract(f, out)
        if acquired and "--prune" in sys.argv and f.exists() and out.exists():
            f.unlink()
